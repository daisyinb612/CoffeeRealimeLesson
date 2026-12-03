package kr.pe.eung.livecam;

/** Detects the end of one utterance from 20 ms frames of mono 16-bit PCM. */
final class SpeechEndpoint {
    static final int FRAME_MS = 20;
    private static final int CALIBRATION_FRAMES = 100 / FRAME_MS;
    private static final int VOICE_FRAMES = 80 / FRAME_MS;
    private static final int END_SILENCE_FRAMES = 1000 / FRAME_MS;
    private static final int NO_SPEECH_FRAMES = 8000 / FRAME_MS;
    private static final int MAX_FRAMES = 45000 / FRAME_MS;
    private static final double MIN_NOISE_RMS = 20;
    private static final double MIN_VOICE_RMS = 90;

    enum Decision { LISTENING, SUBMIT, NO_SPEECH }

    private double noiseRms = Double.POSITIVE_INFINITY;
    private int frames;
    private int consecutiveVoice;
    private int lastVoiceFrame;

    Decision accept(byte[] pcm) {
        double frameRms = rms(pcm);
        frames++;
        if (frames <= CALIBRATION_FRAMES) {
            noiseRms = Math.max(MIN_NOISE_RMS, Math.min(noiseRms, frameRms));
            return Decision.LISTENING;
        }

        double threshold = Math.max(MIN_VOICE_RMS, noiseRms * (lastVoiceFrame == 0 ? 2.2 : 1.6));
        if (frameRms >= threshold) {
            consecutiveVoice++;
            if (consecutiveVoice >= VOICE_FRAMES) lastVoiceFrame = frames;
        } else {
            consecutiveVoice = 0;
            noiseRms += 0.05 * (Math.max(MIN_NOISE_RMS, frameRms) - noiseRms);
        }

        if (lastVoiceFrame == 0 && frames >= NO_SPEECH_FRAMES) return Decision.NO_SPEECH;
        if (lastVoiceFrame > 0 && frames - lastVoiceFrame >= END_SILENCE_FRAMES) return Decision.SUBMIT;
        return frames >= MAX_FRAMES ? Decision.SUBMIT : Decision.LISTENING;
    }

    private static double rms(byte[] pcm) {
        long sum = 0;
        long squares = 0;
        for (int offset = 0; offset < pcm.length; offset += 2) {
            int sample = (pcm[offset + 1] << 8) | (pcm[offset] & 0xff);
            sum += sample;
            squares += (long) sample * sample;
        }
        int samples = pcm.length / 2;
        double mean = (double) sum / samples;
        return Math.sqrt(Math.max(0, (double) squares / samples - mean * mean));
    }
}
