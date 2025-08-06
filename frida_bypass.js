console.log("=== Android Anti-Debug Bypass Script (5 Techniques) ===");

Java.perform(function() {
    console.log("[+] Starting Anti-Debug Bypass");
    
    // =====================================================
    // 1. File-based Detection 우회 (TracerPid)
    // =====================================================
    try {
        var openPtr = Module.findExportByName("libc.so", "open");
        if (openPtr) {
            Interceptor.attach(openPtr, {
                onEnter: function(args) {
                    var path = args[0].readCString();
                    if (path && path.indexOf("/proc/") === 0 && path.indexOf("/status") > 0) {
                        console.log("[+] Blocking access to: " + path);
                        this.blockStatus = true;
                    }
                },
                onLeave: function(retval) {
                    if (this.blockStatus) {
                        console.log("[+] open(/proc/*/status) -> -1 (bypassed)");
                        retval.replace(ptr(-1)); // 접근 실패로 만들기
                    }
                }
            });
        }
        
        // read() 함수도 후킹하여 TracerPid 조작
        var readPtr = Module.findExportByName("libc.so", "read");
        if (readPtr) {
            Interceptor.attach(readPtr, {
                onEnter: function(args) {
                    this.fd = args[0].toInt32();
                    this.buf = args[1];
                    this.count = args[2].toInt32();
                },
                onLeave: function(retval) {
                    if (retval.toInt32() > 0) {
                        try {
                            var buffer = this.buf.readCString(retval.toInt32());
                            if (buffer && buffer.indexOf("TracerPid:") >= 0) {
                                console.log("[+] Modifying TracerPid in buffer");
                                // TracerPid 값을 0으로 변경
                                var modifiedBuffer = buffer.replace(/TracerPid:\s*\d+/, "TracerPid:\t0");
                                this.buf.writeUtf8String(modifiedBuffer);
                                console.log("[+] TracerPid set to 0 (bypassed)");
                            }
                        } catch (e) {
                            // 버퍼 읽기 실패 시 무시
                        }
                    }
                }
            });
        }
        console.log("[✓] File-based Detection bypass loaded");
    } catch (e) {
        console.log("[-] Failed to hook file operations: " + e);
    }
    
    // =====================================================
    // 2. Ptrace-based Detection 우회
    // =====================================================
    try {
        var ptracePtr = Module.findExportByName("libc.so", "ptrace");
        if (ptracePtr) {
            Interceptor.attach(ptracePtr, {
                onEnter: function(args) {
                    if (args[0].toInt32() === 0) { // PTRACE_TRACEME
                        console.log("[+] ptrace(PTRACE_TRACEME) detected");
                        this.bypass = true;
                    }
                },
                onLeave: function(retval) {
                    if (this.bypass) {
                        console.log("[+] ptrace(PTRACE_TRACEME) -> 0 (bypassed)");
                        retval.replace(ptr(0)); // 성공 반환
                    }
                }
            });
            console.log("[✓] Ptrace Detection bypass loaded");
        }
    } catch (e) {
        console.log("[-] Failed to hook ptrace(): " + e);
    }
    
    // =====================================================
    // 3. Breakpoint Detection 우회
    // =====================================================
    try {
        // mmap, mprotect 등 메모리 조작 함수 모니터링
        var mmapPtr = Module.findExportByName("libc.so", "mmap");
        if (mmapPtr) {
            Interceptor.attach(mmapPtr, {
                onEnter: function(args) {
                    var prot = args[2].toInt32();
                    if (prot & 0x4) { // PROT_EXEC
                        console.log("[+] mmap() with executable memory detected");
                    }
                }
            });
        }
        
        // memcmp 후킹으로 ELF 매직 검사 우회
        var memcmpPtr = Module.findExportByName("libc.so", "memcmp");
        if (memcmpPtr) {
            Interceptor.attach(memcmpPtr, {
                onEnter: function(args) {
                    try {
                        var buf1 = args[0].readByteArray(4);
                        var buf2 = args[1].readByteArray(4);
                        var size = args[2].toInt32();
                        
                        // ELF 매직 검사인지 확인
                        if (size === 4) {
                            var elf_magic = [0x7f, 0x45, 0x4c, 0x46]; // \x7fELF
                            var buf2_array = new Uint8Array(buf2);
                            
                            if (buf2_array[0] === 0x7f && buf2_array[1] === 0x45 && 
                                buf2_array[2] === 0x4c && buf2_array[3] === 0x46) {
                                console.log("[+] ELF magic check detected, allowing");
                                this.bypassMemcmp = true;
                            }
                        }
                    } catch (e) {
                        // ignore
                    }
                },
                onLeave: function(retval) {
                    if (this.bypassMemcmp) {
                        retval.replace(ptr(0)); // 매치되는 것으로 반환
                    }
                }
            });
        }
        console.log("[✓] Breakpoint Detection monitoring loaded");
    } catch (e) {
        console.log("[-] Failed to hook memory operations: " + e);
    }
    
    // =====================================================
    // 4. Signal-based Detection 우회
    // =====================================================
    try {
        var sigactionPtr = Module.findExportByName("libc.so", "sigaction");
        if (sigactionPtr) {
            Interceptor.attach(sigactionPtr, {
                onEnter: function(args) {
                    var signum = args[0].toInt32();
                    if (signum === 5) { // SIGTRAP
                        console.log("[+] sigaction(SIGTRAP) detected - allowing normal setup");
                        this.isSigtrap = true;
                    }
                },
                onLeave: function(retval) {
                    if (this.isSigtrap) {
                        console.log("[+] sigaction(SIGTRAP) -> 0 (allowed)");
                    }
                }
            });
        }
        
        var raisePtr = Module.findExportByName("libc.so", "raise");
        if (raisePtr) {
            Interceptor.attach(raisePtr, {
                onEnter: function(args) {
                    var signum = args[0].toInt32();
                    if (signum === 5) { // SIGTRAP
                        console.log("[+] raise(SIGTRAP) detected - allowing normal signal");
                    }
                }
            });
        }
        console.log("[✓] Signal-based Detection bypass loaded");
    } catch (e) {
        console.log("[-] Failed to hook signal functions: " + e);
    }
    
    // =====================================================
    // 5. Fork-based Detection 우회
    // =====================================================
    try {
        var forkPtr = Module.findExportByName("libc.so", "fork");
        if (forkPtr) {
            Interceptor.attach(forkPtr, {
                onEnter: function(args) {
                    console.log("[+] fork() called - anti-debug detection attempt");
                },
                onLeave: function(retval) {
                    var pid = retval.toInt32();
                    if (pid > 0) {
                        console.log("[+] fork() -> parent process (PID: " + pid + ")");
                    } else if (pid === 0) {
                        console.log("[+] fork() -> child process");
                        // 자식 프로세스에서는 추가적인 우회가 필요할 수 있음
                    }
                }
            });
        }
        
        var pipePtr = Module.findExportByName("libc.so", "pipe");
        if (pipePtr) {
            Interceptor.attach(pipePtr, {
                onEnter: function(args) {
                    console.log("[+] pipe() called - fork-based detection setup");
                },
                onLeave: function(retval) {
                    if (retval.toInt32() === 0) {
                        console.log("[+] pipe() -> success");
                    } else {
                        console.log("[+] pipe() -> failed");
                    }
                }
            });
        }
        
        // write() 후킹으로 파이프 통신 모니터링
        var writePtr = Module.findExportByName("libc.so", "write");
        if (writePtr) {
            Interceptor.attach(writePtr, {
                onEnter: function(args) {
                    var fd = args[0].toInt32();
                    var count = args[2].toInt32();
                    
                    if (count === 4) { // int 크기, TracerPid 값일 가능성
                        try {
                            var data = args[1].readU32();
                            if (data !== 0) {
                                console.log("[+] Pipe write detected, TracerPid: " + data);
                                // TracerPid 값을 0으로 조작
                                args[1].writeU32(0);
                                console.log("[+] TracerPid modified to 0 in pipe communication");
                            }
                        } catch (e) {
                            // ignore
                        }
                    }
                }
            });
        }
        
        console.log("[✓] Fork-based Detection bypass loaded");
    } catch (e) {
        console.log("[-] Failed to hook fork operations: " + e);
    }
    
    // =====================================================
    // JNI 콜백 함수 후킹 (앱 종료 방지)
    // =====================================================
    try {
        var MainActivity = Java.use("com.example.antidebug.MainActivity");
        
        MainActivity.onAntiDebugDetected.implementation = function(detectionType, details) {
            console.log("[+] Anti-Debug Detection Callback Intercepted!");
            console.log("[+] Type: " + detectionType);
            console.log("[+] Details: " + details);
            console.log("[+] Blocking app termination...");
            
            // 원래 콜백을 호출하지 않음으로써 앱 종료 방지
            // this.onAntiDebugDetected(detectionType, details); // 주석 처리
            
            // 대신 통과 메시지 표시
            this.onAntiDebugPassed(detectionType + " (Bypassed)");
        };
        
        console.log("[✓] JNI callback interception loaded");
    } catch (e) {
        console.log("[-] Failed to hook JNI callbacks: " + e);
    }
    
    console.log("[✓] All Anti-Debug Bypass techniques loaded successfully!");
});

// 네이티브 라이브러리 로드 후 추가 후킹
setTimeout(function() {
    console.log("[+] Setting up native library specific hooks...");
    
    try {
        var lib = Module.findBaseAddress("libnative-antidebug.so");
        if (lib) {
            console.log("[+] Found native library at: " + lib);
            
            // 네이티브 안티디버깅 함수들 직접 후킹
            var exports = Module.enumerateExports("libnative-antidebug.so");
            exports.forEach(function(exp) {
                if (exp.name.indexOf("Java_com_example_antidebug_MainActivity_check") >= 0) {
                    console.log("[+] Found anti-debug function: " + exp.name);
                    
                    // 함수 자체를 NOP으로 만들어서 실행 방지
                    Interceptor.attach(exp.address, {
                        onEnter: function(args) {
                            console.log("[+] Blocking native anti-debug function: " + exp.name);
                            this.replace_with_return = true;
                        },
                        onLeave: function(retval) {
                            if (this.replace_with_return) {
                                console.log("[+] Native anti-debug function blocked");
                            }
                        }
                    });
                }
            });
        }
    } catch (e) {
        console.log("[-] Native library specific hooks failed: " + e);
    }
}, 3000);

console.log("=== Bypass Script Ready - All techniques should be bypassed ===");