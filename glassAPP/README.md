# Coffee LiveCam 开发版

这是基于 EKLiveCam 1.0.0 的 Rokid Glasses 端 APK 二次开发目录。开发版应用 ID 为 `com.coffeerealtime.livecam`。原件保存在 `original/EKLiveCam_v1.0.0.apk`，SHA-256 为 `eb79de7276098ea0cb9623c65982f2a5729c53de2cee89e7a214a5eb13f9e026`。

眼镜版通过 HTTPS 向服务器主动发送摄像头画面。安装对应编号的 APK 并联网，进入应用后轻触眼镜开始推流，返回或退出应用停止推流。服务器在固定的 `rokid-0321` 和 `rokid-0935` 地址分发直播。

## 开发和打包

`decoded/` 是 Apktool 解出的资源、Manifest 和 Smali 字节码工程。相机采集和眼镜按键由 `decoded/smali_classes2/kr/pe/eung/livecam/MainActivity.smali` 处理，HTTPS 上传在 `src/kr/pe/eung/livecam/CloudPublisher.java` 中实现。

准备 Java、Apktool 3.0.3、Android Build Tools 34 和 Android 的 `android.jar`。默认工具目录是 `.tools/android-14`。请安装 Android SDK Platform 31，或用 `ANDROID_JAR` 指定 API 31 或更新的 `android.jar`。可用 `ANDROID_BUILD_TOOLS` 指定工具路径。首次构建会下载 OkHttp 和 Okio，可通过 `COFFEE_MAVEN_BASE` 使用 Maven 镜像。

```sh
./build.sh 0321 /path/to/publish.json
./build.sh 0935 /path/to/publish.json
```

输出为 `build/CoffeeLiveCam-0321.apk` 和 `build/CoffeeLiveCam-0935.apk`。打包所用的 `publish.json` 与服务器使用同一份配置。请保管配置、APK 和 `.signing/` 下的开发签名，后续覆盖安装同一应用要沿用该签名。

## 安装和试流

开启眼镜 USB 调试后，用 `adb devices -l` 核对目标并安装对应 APK。以下以 `0321` 为例。

```sh
adb -s SERIAL install -r build/CoffeeLiveCam-0321.apk
adb -s SERIAL shell am start -n com.coffeerealtime.livecam/kr.pe.eung.livecam.MainActivity
```

首次使用时授予相机权限。眼镜连上可访问接收服务的网络后，进入应用，轻触开始，等界面显示对应编号和“正在推流”。在评分网页选择对应编号即可观看。退出应用界面会停止推流。

## 眼镜实时问答

问答连接成功后，眼镜显示「Qwen 问答已连接」并播放一次开场白。直播期间单指轻触一次开始录音，说完停顿约一秒后自动提交。首次提问时允许麦克风权限。约八秒未检测到说话时会取消本轮并提示重试。App 失去窗口焦点时取消正在进行的问答。屏幕在推流状态下方显示「正在和 Qwen 对话」及当前进度。眼镜通过自家后端接收回复并从镜腿扬声器播放。打包配置可用 `https_realtime_base` 指定 HTTPS 服务根地址，默认为 JPEG 接收地址同域名下的 `/api/v1/rokid`。

服务器部署与模型配置见 [实时后端](../realtime_forglass/README.md)。
