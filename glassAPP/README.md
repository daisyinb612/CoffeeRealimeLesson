# Coffee LiveCam 开发版

这是基于 EKLiveCam 1.0.0 的 Rokid Glasses 端 APK 二次开发目录。开发版应用 ID 为 `com.coffeerealtime.livecam`。原件保存在 `original/EKLiveCam_v1.0.0.apk`，SHA-256 为 `eb79de7276098ea0cb9623c65982f2a5729c53de2cee89e7a214a5eb13f9e026`。

## 开发和打包

`decoded/` 是 Apktool 解出的资源、Manifest 和 Smali 字节码工程。应用代码保留了原作者的类名，可在 `decoded/smali_classes2/kr/pe/eung/livecam/` 修改相机采集和 MJPEG 服务逻辑。修改界面文案时编辑 `decoded/res/` 中的字符串。原始 Kotlin 和 Gradle 工程未随 APK 提供。

在本机终端运行：

```sh
cd /Users/daisy/Desktop/github/CoffeeRealtime/glassAPP
./build.sh
```

输出在 `build/CoffeeLiveCam-dev.apk`。构建工具安装于本目录的 `.tools/`。脚本使用 Java、Apktool、Android Build Tools 和本地开发签名。请保管 `.signing/`，后续覆盖安装同一应用需要沿用该签名。

## 安装和试流

在眼镜上开启 USB 调试，连接 Mac 并在眼镜上允许调试。进入本目录后，先用 `adb devices -l` 核对目标；只有一台已授权设备时运行：

```sh
adb install -r build/CoffeeLiveCam-dev.apk
adb shell am start -n com.coffeerealtime.livecam/kr.pe.eung.livecam.MainActivity
```

首次使用时授予相机权限，让眼镜和拉流电脑接入可互访的 Wi-Fi。停止原版推流后启动开发版，以免同时占用摄像头和 8080 端口。按眼镜上显示的地址访问画面。这个版本提供局域网 MJPEG 视频，供同网段设备拉流；如需评分网页播放 HLS，需要由转发端转换。实机验收应检查画面方向、能否看清电子秤读数，以及持续取流是否稳定。
