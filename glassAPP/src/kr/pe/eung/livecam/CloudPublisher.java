package kr.pe.eung.livecam;

import android.app.Activity;
import android.widget.TextView;

import java.io.DataOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.net.URI;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.TimeUnit;
import javax.net.ssl.HttpsURLConnection;

final class CloudPublisher implements Runnable {
    private static final int MAX_BATCH_BYTES = 2 * 1024 * 1024;
    private static final long SAMPLE_NANOS = 100_000_000;
    private static final int BATCH_FRAMES = 5;

    private final TextView status;
    private final RealtimeSession realtime;
    private final ArrayBlockingQueue<byte[]> frames = new ArrayBlockingQueue<>(BATCH_FRAMES);
    private final Thread worker = new Thread(this, "coffee-cloud-publisher");
    private volatile boolean running;
    private volatile HttpsURLConnection connection;
    private long lastFrameAt;
    private String lastStatus;
    private String streamStatus = "连接服务器…";
    private String questionStatus = "";

    CloudPublisher(Activity activity, TextView status) {
        this.status = status;
        this.realtime = new RealtimeSession(activity, this::showQuestionStatus);
    }

    void startQuestion() {
        realtime.startQuestion();
    }

    void setQuestionForeground(boolean visible) {
        realtime.setForeground(visible);
    }

    void microphonePermissionResult() {
        realtime.microphonePermissionResult();
    }

    static String standbyText() {
        return PublishSettings.DEVICE + " · 待推流";
    }

    void start() {
        running = true;
        realtime.start();
        worker.start();
    }

    boolean wantsFrame() {
        long now = System.nanoTime();
        if (!running || now - lastFrameAt < SAMPLE_NANOS) {
            return false;
        }
        lastFrameAt = now;
        return true;
    }

    void offer(byte[] jpeg) {
        if (running && jpeg.length <= MAX_BATCH_BYTES - 4 && !frames.offer(jpeg)) {
            frames.poll();
            frames.offer(jpeg);
        }
    }

    void stop() {
        running = false;
        realtime.stop();
        worker.interrupt();
        frames.clear();
        HttpsURLConnection active = connection;
        if (active != null) {
            new Thread(active::disconnect, "coffee-close-publisher").start();
        }
    }

    @Override
    public void run() {
        show("连接服务器…");
        while (running) {
            try {
                List<byte[]> batch = nextBatch();
                if (!batch.isEmpty() && running) {
                    int result = upload(batch);
                    if (result == 204) {
                        show("正在推流");
                        continue;
                    }
                    show(result == 401 || result == 403 ? "推流凭据无效" : "服务器返回 " + result + "，正在重试");
                    Thread.sleep(2000);
                }
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                return;
            } catch (IOException e) {
                show("连接中断，正在重试");
                try {
                    Thread.sleep(1500);
                } catch (InterruptedException interrupted) {
                    Thread.currentThread().interrupt();
                    return;
                }
            }
        }
    }

    private List<byte[]> nextBatch() throws InterruptedException {
        List<byte[]> batch = new ArrayList<>(BATCH_FRAMES);
        byte[] first = frames.poll(1, TimeUnit.SECONDS);
        if (first == null) {
            return batch;
        }
        batch.add(first);
        int bytes = first.length + 4;
        long deadline = System.nanoTime() + TimeUnit.MILLISECONDS.toNanos(450);
        while (batch.size() < BATCH_FRAMES) {
            long remaining = deadline - System.nanoTime();
            if (remaining <= 0) {
                break;
            }
            byte[] next = frames.poll(remaining, TimeUnit.NANOSECONDS);
            if (next == null || bytes + next.length + 4 > MAX_BATCH_BYTES) {
                break;
            }
            batch.add(next);
            bytes += next.length + 4;
        }
        return batch;
    }

    private int upload(List<byte[]> batch) throws IOException {
        int length = 0;
        for (byte[] frame : batch) {
            length += frame.length + 4;
        }
        HttpsURLConnection request = (HttpsURLConnection) URI.create(PublishSettings.ENDPOINT).toURL().openConnection();
        connection = request;
        try {
            if (!running) {
                return 0;
            }
            request.setInstanceFollowRedirects(false);
            request.setConnectTimeout(5000);
            request.setReadTimeout(5000);
            request.setRequestMethod("POST");
            request.setRequestProperty("Content-Type", "application/octet-stream");
            request.setRequestProperty("Authorization", "Bearer " + PublishSettings.TOKEN);
            String sessionId = realtime.sessionId();
            if (sessionId != null) {
                request.setRequestProperty("X-Session-ID", sessionId);
            }
            request.setDoOutput(true);
            request.setFixedLengthStreamingMode(length);
            try (OutputStream output = request.getOutputStream();
                 DataOutputStream data = new DataOutputStream(output)) {
                for (byte[] frame : batch) {
                    data.writeInt(frame.length);
                    data.write(frame);
                }
            }
            return request.getResponseCode();
        } finally {
            request.disconnect();
            connection = null;
        }
    }

    private void show(String text) {
        if (!running || text.equals(lastStatus)) {
            return;
        }
        lastStatus = text;
        status.post(() -> {
            streamStatus = text;
            renderStatus();
        });
    }

    private void showQuestionStatus(String text) {
        status.post(() -> {
            questionStatus = text;
            renderStatus();
        });
    }

    private void renderStatus() {
        if (running) {
            status.setText(PublishSettings.DEVICE + " · " + streamStatus + "\n" + questionStatus);
        }
    }
}
