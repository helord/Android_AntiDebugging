package com.example.antidebug;

import android.os.Bundle;
import android.util.Log;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;

public class MainActivity extends AppCompatActivity {

    private static final String TAG = "AntiDebug";
    private TextView statusText;
    private Thread antiDebugThread;

    // 네이티브 라이브러리 로드
    static {
        System.loadLibrary("native-antidebug");
    }

    // 네이티브 함수 선언
    public native boolean isDebuggerAttached();

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);
        statusText = findViewById(R.id.statusText);

        // 앱이 시작될 때 안티디버깅 감시 스레드 시작
        startAntiDebugCheck();
    }

    private void startAntiDebugCheck() {
        antiDebugThread = new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    while (!Thread.currentThread().isInterrupted()) {
                        // 2초마다 디버거 연결 여부 확인
                        if (isDebuggerAttached()) {
                            Log.e(TAG, "Debugger detected, terminating application.");
                            // UI 스레드에서 앱 종료 처리
                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    handleDetection();
                                }
                            });
                            // 스레드 중단
                            break;
                        } else {
                            Log.d(TAG, "No debugger detected.");
                            // UI 업데이트 (선택적)
                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    statusText.setText("✅ Anti-Debug: Running and Monitoring...");
                                }
                            });
                        }
                        // 2초 대기
                        Thread.sleep(2000);
                    }
                } catch (InterruptedException e) {
                    Log.i(TAG, "Anti-debug thread interrupted.");
                    Thread.currentThread().interrupt();
                }
            }
        }, "AntiDebugThread");

        antiDebugThread.start();
        Log.i(TAG, "Anti-debug monitoring thread started.");
    }

    private void handleDetection() {
        String message = "🚨 ANTI-DEBUG DETECTED 🚨\n" +
                         "Terminating app...";
        statusText.setText(message);
        
        // 잠시 후 앱 종료 (사용자가 메시지를 볼 수 있도록)
        new android.os.Handler().postDelayed(new Runnable() {
            @Override
            public void run() {
                System.exit(0);
            }
        }, 1000);
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        // 액티비티가 종료될 때 스레드 정리
        if (antiDebugThread != null) {
            antiDebugThread.interrupt();
        }
    }
}
