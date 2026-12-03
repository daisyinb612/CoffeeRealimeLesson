package kr.pe.eung.livecam;

import android.Manifest;
import android.app.Activity;
import android.content.pm.PackageManager;
import android.content.res.AssetFileDescriptor;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioRecord;
import android.media.AudioTrack;
import android.media.MediaPlayer;
import android.media.MediaRecorder;
import android.os.SystemClock;

import org.json.JSONException;
import org.json.JSONObject;

import java.io.IOException;
import java.util.UUID;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.function.Consumer;

import okhttp3.MediaType;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import okhttp3.WebSocket;
import okhttp3.WebSocketListener;
import okio.ByteString;

final class RealtimeSession {
    private static final int MICROPHONE_PERMISSION = 407;
    private static final int INPUT_RATE = 16000;
    private static final int INPUT_CHUNK = INPUT_RATE * 2 * SpeechEndpoint.FRAME_MS / 1000;
    private static final long MAX_AUDIO_QUEUE_BYTES = 64000;
    private static final long RECORD_READ_TIMEOUT_MS = 2000;
    private static final String READY = "Qwen 问答已连接 · 轻触提问";
    private static final String CONVERSATION = "正在和 Qwen 对话";
    private static final AudioAttributes SPEECH_AUDIO = new AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build();
    private static final MediaType JSON = MediaType.parse("application/json");
    private static final OkHttpClient HTTP = new OkHttpClient.Builder()
            .connectTimeout(5, TimeUnit.SECONDS)
            .readTimeout(6, TimeUnit.SECONDS)
            .pingInterval(15, TimeUnit.SECONDS)
            .followRedirects(false)
            .followSslRedirects(false)
            .build();

    private final Activity activity;
    private final Consumer<String> status;
    private final ScheduledExecutorService control = Executors.newSingleThreadScheduledExecutor();
    private final String sessionId = UUID.randomUUID().toString();
    private volatile boolean active;
    private volatile boolean registered;
    private WebSocket socket;
    private boolean ready;
    private boolean foreground = true;
    private boolean permissionPending;
    private boolean startOnResume;
    private boolean greeted;
    private MediaPlayer greeting;
    private Turn turn;

    RealtimeSession(Activity activity, Consumer<String> status) {
        this.activity = activity;
        this.status = status;
    }

    void start() {
        active = true;
        show("正在连接 Qwen 问答…");
        control.execute(this::connect);
    }

    String sessionId() {
        return registered && active ? sessionId : null;
    }

    void stop() {
        active = false;
        control.execute(() -> {
            stopGreeting();
            discardTurn();
            if (socket != null) {
                socket.cancel();
                socket = null;
            }
            if (registered) {
                try {
                    post("/sessions/" + sessionId + "/end", new JSONObject());
                } catch (IOException | JSONException ignored) {
                    // The server will close the scene after its reconnect grace period.
                }
            }
            control.shutdown();
        });
    }

    void startQuestion() {
        dispatch(() -> {
            if (!foreground || !ready || turn != null || permissionPending) return;
            if (hasMicrophonePermission()) {
                begin();
            } else {
                stopGreeting();
                permissionPending = true;
                show("请允许麦克风");
                activity.runOnUiThread(() -> {
                    if (active && !activity.isFinishing()) {
                        activity.requestPermissions(new String[]{Manifest.permission.RECORD_AUDIO}, MICROPHONE_PERMISSION);
                    }
                });
            }
        });
    }

    void microphonePermissionResult() {
        dispatch(() -> {
            if (!permissionPending) return;
            permissionPending = false;
            if (!hasMicrophonePermission()) {
                show("麦克风未授权 · 轻触重试");
            } else if (ready) {
                if (foreground) begin();
                else startOnResume = true;
            }
        });
    }

    void setForeground(boolean visible) {
        dispatch(() -> {
            foreground = visible;
            if (!visible) {
                stopGreeting();
                if (turn != null) fail(turn, READY);
                return;
            }
            boolean start = startOnResume;
            startOnResume = false;
            if (ready && start) begin();
            else if (ready) playGreeting();
        });
    }

    private boolean hasMicrophonePermission() {
        return activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED;
    }

    private void connect() {
        if (!active || socket != null) return;
        try {
            if (!registered) {
                JSONObject body = new JSONObject().put("device_id", PublishSettings.DEVICE)
                        .put("session_id", sessionId);
                registered = "active".equals(post("/sessions", body).optString("status"));
                if (!registered) {
                    show("请重新开启直播");
                    return;
                }
            }
            Request request = request("/realtime/" + PublishSettings.DEVICE + "?session_id=" + sessionId).build();
            socket = HTTP.newWebSocket(request, new WebSocketListener() {
                @Override public void onMessage(WebSocket ws, String text) {
                    dispatch(() -> handle(ws, text));
                }

                @Override public void onMessage(WebSocket ws, ByteString data) {
                    dispatch(() -> audio(ws, data.toByteArray()));
                }

                @Override public void onClosing(WebSocket ws, int code, String reason) {
                    ws.close(code, reason);
                }

                @Override public void onClosed(WebSocket ws, int code, String reason) {
                    dispatch(() -> disconnected(ws));
                }

                @Override public void onFailure(WebSocket ws, Throwable error, Response response) {
                    dispatch(() -> {
                        if (response != null && response.code() == 403) registered = false;
                        disconnected(ws);
                    });
                }
            });
        } catch (IOException | JSONException e) {
            show("Qwen 问答连接失败 · 正在重试");
            retry();
        }
    }

    private void dispatch(Runnable job) {
        if (active) {
            try {
                control.execute(() -> {
                    if (active) job.run();
                });
            } catch (java.util.concurrent.RejectedExecutionException ignored) {
                // Activity has already closed the connection.
            }
        }
    }

    private void retry() {
        if (active) control.schedule(this::connect, 2, TimeUnit.SECONDS);
    }

    private void disconnected(WebSocket source) {
        if (source != socket) return;
        socket = null;
        ready = false;
        stopGreeting();
        show("Qwen 问答连接中断 · 正在重试");
        discardTurn();
        retry();
    }

    private Request.Builder request(String path) {
        return new Request.Builder().url(PublishSettings.REALTIME_BASE + path)
                .header("Authorization", "Bearer " + PublishSettings.TOKEN);
    }

    private JSONObject post(String path, JSONObject body) throws IOException, JSONException {
        Request request = request(path).post(RequestBody.create(JSON, body.toString())).build();
        try (Response response = HTTP.newCall(request).execute()) {
            if (!response.isSuccessful() || response.body() == null) {
                throw new IOException("HTTP " + response.code());
            }
            return new JSONObject(response.body().string());
        }
    }

    private boolean event(Turn current, String name) {
        try {
            JSONObject data = new JSONObject().put("type", name).put("turn_id", current.id);
            return current.socket.send(data.toString());
        } catch (JSONException e) {
            return false;
        }
    }

    private void begin() {
        if (turn != null) return;
        stopGreeting();
        Turn current = new Turn(socket);
        if (!event(current, "turn.start")) {
            show("连接已断开");
            return;
        }
        turn = current;
        show(CONVERSATION + " · 正在听，说完自动提交");
        new Thread(() -> record(current), "coffee-microphone").start();
    }

    private void record(Turn current) {
        AudioRecord recorder = null;
        SpeechEndpoint endpoint = new SpeechEndpoint();
        SpeechEndpoint.Decision decision = SpeechEndpoint.Decision.LISTENING;
        try {
            if (current.cancelled) return;
            int minimum = AudioRecord.getMinBufferSize(INPUT_RATE, AudioFormat.CHANNEL_IN_MONO,
                    AudioFormat.ENCODING_PCM_16BIT);
            if (minimum <= 0) throw new IOException("麦克风格式不可用");
            recorder = new AudioRecord(MediaRecorder.AudioSource.MIC, INPUT_RATE, AudioFormat.CHANNEL_IN_MONO,
                    AudioFormat.ENCODING_PCM_16BIT, Math.max(minimum, INPUT_CHUNK * 4));
            if (recorder.getState() != AudioRecord.STATE_INITIALIZED) throw new IOException("麦克风不可用");
            recorder.startRecording();
            if (recorder.getRecordingState() != AudioRecord.RECORDSTATE_RECORDING) {
                throw new IOException("麦克风没有开始录音");
            }
            byte[] buffer = new byte[INPUT_CHUNK];
            int filled = 0;
            long lastAudio = SystemClock.elapsedRealtime();
            while (!current.cancelled && decision == SpeechEndpoint.Decision.LISTENING) {
                int size = recorder.read(buffer, filled, buffer.length - filled, AudioRecord.READ_NON_BLOCKING);
                if (size < 0) throw new IOException("录音失败");
                if (size == 0) {
                    if (SystemClock.elapsedRealtime() - lastAudio >= RECORD_READ_TIMEOUT_MS) {
                        throw new IOException("没有收到麦克风数据");
                    }
                    Thread.sleep(10);
                    continue;
                }
                lastAudio = SystemClock.elapsedRealtime();
                filled += size;
                if (filled < buffer.length) continue;
                decision = endpoint.accept(buffer);
                if (current.cancelled || decision == SpeechEndpoint.Decision.NO_SPEECH) break;
                if (current.socket.queueSize() > MAX_AUDIO_QUEUE_BYTES
                        || !current.socket.send(ByteString.of(buffer))) {
                    throw new IOException("录音发送失败");
                }
                filled = 0;
            }
        } catch (IOException | InterruptedException | RuntimeException e) {
            dispatch(() -> fail(current, "无法录音或上传"));
            return;
        } finally {
            if (recorder != null) {
                try {
                    if (recorder.getRecordingState() == AudioRecord.RECORDSTATE_RECORDING) recorder.stop();
                } finally {
                    recorder.release();
                }
            }
        }

        boolean submit = decision == SpeechEndpoint.Decision.SUBMIT;
        dispatch(() -> {
            if (turn != current || current.cancelled) return;
            if (!submit) {
                fail(current, "没有听到说话 · 轻触重试");
            } else if (event(current, "turn.commit")) {
                show(CONVERSATION + " · 等待回答");
            } else {
                fail(current, "连接已断开");
            }
        });
    }

    private void handle(WebSocket source, String message) {
        if (source != socket) return;
        try {
            JSONObject data = new JSONObject(message);
            String kind = data.optString("type");
            if ("session.ready".equals(kind)) {
                ready = true;
                show(READY);
                playGreeting();
                return;
            }
            Turn current = turn;
            if (current == null || !current.id.equals(data.optString("turn_id"))) return;
            if ("reply.start".equals(kind)) {
                int rate = data.getInt("sample_rate");
                show(CONVERSATION + " · 正在回答");
                new Thread(() -> play(current, rate), "coffee-speaker").start();
            } else if ("reply.end".equals(kind)) {
                current.finished = true;
            } else if ("turn.error".equals(kind) || "turn.cancelled".equals(kind)) {
                String code = data.optString("code");
                discardTurn();
                show("no_fresh_frame".equals(code) ? "画面暂不可用 · 轻触重试" :
                        "no_audio".equals(code) ? "没有录到声音 · 轻触重试" :
                        "provider_not_configured".equals(code) ? "模型凭据未配置" : "问答未完成 · 轻触重试");
            }
        } catch (JSONException e) {
            if (turn != null) fail(turn, "回复格式错误");
        }
    }

    private void audio(WebSocket source, byte[] data) {
        if (source == socket && turn != null && !turn.cancelled && !turn.audio.offer(data)) {
            fail(turn, "语音缓冲已满");
        }
    }

    private void playGreeting() {
        if (greeted || !foreground) return;
        greeted = true;
        try (AssetFileDescriptor asset = activity.getAssets().openFd("qwen_greeting.mp3")) {
            MediaPlayer player = new MediaPlayer();
            greeting = player;
            player.setAudioAttributes(SPEECH_AUDIO);
            player.setDataSource(asset.getFileDescriptor(), asset.getStartOffset(), asset.getLength());
            player.setOnPreparedListener(prepared -> dispatch(() -> {
                if (greeting == prepared) prepared.start();
            }));
            player.setOnCompletionListener(completed -> dispatch(() -> {
                if (greeting == completed) stopGreeting();
            }));
            player.setOnErrorListener((failed, what, extra) -> {
                dispatch(() -> {
                    if (greeting == failed) {
                        stopGreeting();
                        show("开场白播音失败 · 轻触提问");
                    }
                });
                return true;
            });
            player.prepareAsync();
        } catch (IOException | RuntimeException e) {
            stopGreeting();
            show("开场白播音失败 · 轻触提问");
        }
    }

    private void stopGreeting() {
        if (greeting != null) {
            greeting.release();
            greeting = null;
        }
    }

    private void play(Turn current, int rate) {
        AudioTrack player = null;
        try {
            int minimum = AudioTrack.getMinBufferSize(rate, AudioFormat.CHANNEL_OUT_MONO,
                    AudioFormat.ENCODING_PCM_16BIT);
            if (minimum <= 0) throw new IOException("输出采样率不可用");
            player = new AudioTrack.Builder().setAudioAttributes(SPEECH_AUDIO)
                    .setAudioFormat(new AudioFormat.Builder().setSampleRate(rate)
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
                    .setBufferSizeInBytes(minimum).setTransferMode(AudioTrack.MODE_STREAM).build();
            if (player.getState() != AudioTrack.STATE_INITIALIZED) throw new IOException("扬声器不可用");
            player.play();
            long samples = 0;
            while (!current.cancelled && (!current.finished || !current.audio.isEmpty())) {
                byte[] chunk = current.audio.poll(50, TimeUnit.MILLISECONDS);
                if (chunk == null) continue;
                int offset = 0;
                while (offset < chunk.length && !current.cancelled) {
                    int wrote = player.write(chunk, offset, chunk.length - offset);
                    if (wrote <= 0) throw new IOException("播放失败");
                    offset += wrote;
                    samples += wrote / 2;
                }
            }
            long drainDeadline = SystemClock.elapsedRealtime() + 3000;
            while (!current.cancelled && (player.getPlaybackHeadPosition() & 0xffffffffL) < samples) {
                if (SystemClock.elapsedRealtime() >= drainDeadline) {
                    throw new IOException("等待播音结束超时");
                }
                Thread.sleep(20);
            }
            dispatch(() -> {
                if (turn == current) {
                    turn = null;
                    show(READY);
                }
            });
        } catch (IOException | InterruptedException | RuntimeException e) {
            dispatch(() -> fail(current, "眼镜播音失败"));
        } finally {
            if (player != null) {
                if (player.getPlayState() == AudioTrack.PLAYSTATE_PLAYING) {
                    player.pause();
                    player.flush();
                }
                player.release();
            }
        }
    }

    private void fail(Turn current, String message) {
        if (turn != current) return;
        event(current, "turn.cancel");
        discardTurn();
        show(message);
    }

    private void discardTurn() {
        if (turn != null) {
            turn.cancelled = true;
            turn.audio.clear();
            turn = null;
        }
    }

    private void show(String message) {
        if (active) status.accept(message);
    }

    private static final class Turn {
        final String id = UUID.randomUUID().toString();
        final WebSocket socket;
        final ArrayBlockingQueue<byte[]> audio = new ArrayBlockingQueue<>(160);
        volatile boolean finished;
        volatile boolean cancelled;

        Turn(WebSocket socket) {
            this.socket = socket;
        }
    }
}
