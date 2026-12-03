.class public final Lkr/pe/eung/livecam/MainActivity;
.super Landroidx/appcompat/app/AppCompatActivity;
.source "MainActivity.kt"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lkr/pe/eung/livecam/MainActivity$Companion;
    }
.end annotation

.annotation runtime Lkotlin/Metadata;
    d1 = {
        "\u0000V\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0008\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0002\n\u0002\u0008\u0002\n\u0002\u0018\u0002\n\u0002\u0008\u0004\n\u0002\u0018\u0002\n\u0002\u0008\u0003\n\u0002\u0010\u0012\n\u0000\n\u0002\u0018\u0002\n\u0002\u0008\u0008\u0018\u0000 %2\u00020\u0001:\u0001%B\u0005\u00a2\u0006\u0002\u0010\u0002J\u0008\u0010\u000f\u001a\u00020\u0010H\u0002J\u0010\u0010\u0011\u001a\u00020\u00082\u0006\u0010\u0012\u001a\u00020\u0013H\u0016J\u0008\u0010\u0014\u001a\u00020\u0008H\u0002J\u0008\u0010\u0015\u001a\u00020\u0010H\u0002J\u0012\u0010\u0016\u001a\u00020\u00102\u0008\u0010\u0017\u001a\u0004\u0018\u00010\u0018H\u0014J\u0008\u0010\u0019\u001a\u00020\u0010H\u0014J\u0008\u0010\u001a\u001a\u00020\u0010H\u0014J\u0010\u0010\u001b\u001a\u00020\u001c2\u0006\u0010\u001d\u001a\u00020\u001eH\u0002J\u0008\u0010\u001f\u001a\u00020\u0010H\u0002J\u0008\u0010 \u001a\u00020\u0010H\u0002J\u0008\u0010!\u001a\u00020\u0010H\u0002J\u0008\u0010\"\u001a\u00020\u0010H\u0002J\u0008\u0010#\u001a\u00020\u0010H\u0002J\u0008\u0010$\u001a\u00020\u0010H\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0082.\u00a2\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0006X\u0082.\u00a2\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\u0008X\u0082\u000e\u00a2\u0006\u0002\n\u0000R\u000e\u0010\t\u001a\u00020\nX\u0082\u0004\u00a2\u0006\u0002\n\u0000R\u0010\u0010\u000b\u001a\u0004\u0018\u00010\u000cX\u0082\u000e\u00a2\u0006\u0002\n\u0000R\u000e\u0010\r\u001a\u00020\u000eX\u0082\u0004\u00a2\u0006\u0002\n\u0000\u00a8\u0006&"
    }
    d2 = {
        "Lkr/pe/eung/livecam/MainActivity;",
        "Landroidx/appcompat/app/AppCompatActivity;",
        "()V",
        "binding",
        "Lkr/pe/eung/livecam/databinding/ActivityMainBinding;",
        "cameraExecutor",
        "Ljava/util/concurrent/ExecutorService;",
        "isStreaming",
        "",
        "jpegOutputStream",
        "Ljava/io/ByteArrayOutputStream;",
        "mjpegServer",
        "Lkr/pe/eung/livecam/MjpegServer;",
        "rotationMatrix",
        "Landroid/graphics/Matrix;",
        "checkWifiAndProceed",
        "",
        "dispatchKeyEvent",
        "event",
        "Landroid/view/KeyEvent;",
        "hasCameraPermission",
        "hideSystemUi",
        "onCreate",
        "savedInstanceState",
        "Landroid/os/Bundle;",
        "onDestroy",
        "onResume",
        "processImageProxy",
        "",
        "imageProxy",
        "Landroidx/camera/core/ImageProxy;",
        "requestCameraPermission",
        "showNoWifiDialog",
        "startCamera",
        "startStreaming",
        "stopStreaming",
        "updateUi",
        "Companion",
        "app_release"
    }
    k = 0x1
    mv = {
        0x1,
        0x9,
        0x0
    }
    xi = 0x30
.end annotation


# static fields
.field private static final CAMERA_PERMISSION_REQUEST:I = 0x64

.field public static final Companion:Lkr/pe/eung/livecam/MainActivity$Companion;

.field private static final SERVER_PORT:I = 0x1f90

.field private static final TAG:Ljava/lang/String; = "EKLiveCam"

.field private static final TARGET_RESOLUTION:Landroid/util/Size;


# instance fields
.field private binding:Lkr/pe/eung/livecam/databinding/ActivityMainBinding;

.field private cameraExecutor:Ljava/util/concurrent/ExecutorService;

.field private volatile isStreaming:Z

.field private final jpegOutputStream:Ljava/io/ByteArrayOutputStream;

.field private volatile cloudPublisher:Lkr/pe/eung/livecam/CloudPublisher;

.field private final rotationMatrix:Landroid/graphics/Matrix;


# direct methods

.method public static synthetic $r8$lambda$f5HC1dAdTJYGFBQvJ5bHGmjwFSM(Lcom/google/common/util/concurrent/ListenableFuture;Lkr/pe/eung/livecam/MainActivity;)V
    .locals 0

    invoke-static {p0, p1}, Lkr/pe/eung/livecam/MainActivity;->startCamera$lambda$4(Lcom/google/common/util/concurrent/ListenableFuture;Lkr/pe/eung/livecam/MainActivity;)V

    return-void
.end method


.method public static synthetic $r8$lambda$yCyiqt7Ixkf34H-JFVeVExgqaPQ(Lkr/pe/eung/livecam/MainActivity;Landroidx/camera/core/ImageProxy;)V
    .locals 0

    invoke-static {p0, p1}, Lkr/pe/eung/livecam/MainActivity;->startCamera$lambda$4$lambda$3(Lkr/pe/eung/livecam/MainActivity;Landroidx/camera/core/ImageProxy;)V

    return-void
.end method

.method static constructor <clinit>()V
    .locals 3

    new-instance v0, Lkr/pe/eung/livecam/MainActivity$Companion;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Lkr/pe/eung/livecam/MainActivity$Companion;-><init>(Lkotlin/jvm/internal/DefaultConstructorMarker;)V

    sput-object v0, Lkr/pe/eung/livecam/MainActivity;->Companion:Lkr/pe/eung/livecam/MainActivity$Companion;

    .line 46
    new-instance v0, Landroid/util/Size;

    const/16 v1, 0x500

    const/16 v2, 0x2d0

    invoke-direct {v0, v1, v2}, Landroid/util/Size;-><init>(II)V

    sput-object v0, Lkr/pe/eung/livecam/MainActivity;->TARGET_RESOLUTION:Landroid/util/Size;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 31
    invoke-direct {p0}, Landroidx/appcompat/app/AppCompatActivity;-><init>()V

    .line 39
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    iput-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->jpegOutputStream:Ljava/io/ByteArrayOutputStream;

    .line 40
    new-instance v0, Landroid/graphics/Matrix;

    invoke-direct {v0}, Landroid/graphics/Matrix;-><init>()V

    iput-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->rotationMatrix:Landroid/graphics/Matrix;

    return-void
.end method


.method private final hasCameraPermission()Z
    .locals 2

    .line 92
    move-object v0, p0

    check-cast v0, Landroid/content/Context;

    const-string v1, "android.permission.CAMERA"

    invoke-static {v0, v1}, Landroidx/core/content/ContextCompat;->checkSelfPermission(Landroid/content/Context;Ljava/lang/String;)I

    move-result v0

    if-nez v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method

.method private final hideSystemUi()V
    .locals 2

    .line 69
    invoke-virtual {p0}, Lkr/pe/eung/livecam/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v0

    const/16 v1, 0x1006

    invoke-virtual {v0, v1}, Landroid/view/View;->setSystemUiVisibility(I)V

    return-void
.end method

.method private final processImageProxy(Landroidx/camera/core/ImageProxy;)[B
    .locals 8

    .line 163
    invoke-interface {p1}, Landroidx/camera/core/ImageProxy;->getImageInfo()Landroidx/camera/core/ImageInfo;

    move-result-object v0

    invoke-interface {v0}, Landroidx/camera/core/ImageInfo;->getRotationDegrees()I

    move-result v0

    .line 166
    invoke-interface {p1}, Landroidx/camera/core/ImageProxy;->toBitmap()Landroid/graphics/Bitmap;

    move-result-object p1

    const-string v1, "toBitmap(...)"

    invoke-static {p1, v1}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    # Crop in sensor coordinates, respecting the orientation CameraX reports.
    # A quarter-turn swaps the crop axes. The crop and resize introduce no rotation.
    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getWidth()I
    move-result v2
    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getHeight()I
    move-result v3
    rem-int/lit16 v1, v0, 0xb4
    if-nez v1, :swapped_axes
    const/16 v4, 0x9
    const/16 v5, 0x10
    goto :crop_dimensions
    :swapped_axes
    const/16 v4, 0x10
    const/16 v5, 0x9

    :crop_dimensions
    div-int v6, v2, v4
    div-int v7, v3, v5
    invoke-static {v6, v7}, Ljava/lang/Math;->min(II)I
    move-result v1
    mul-int/2addr v4, v1
    mul-int/2addr v5, v1
    sub-int/2addr v2, v4
    div-int/lit8 v2, v2, 0x2
    sub-int/2addr v3, v5
    div-int/lit8 v3, v3, 0x2

    # 9 * 80 by 16 * 80 gives 720 x 1280 after the normal sensor correction.
    const/16 v7, 0x50
    int-to-float v7, v7
    int-to-float v1, v1
    div-float/2addr v7, v1
    iget-object v6, p0, Lkr/pe/eung/livecam/MainActivity;->rotationMatrix:Landroid/graphics/Matrix;
    invoke-virtual {v6, v7, v7}, Landroid/graphics/Matrix;->setScale(FF)V
    int-to-float v0, v0
    invoke-virtual {v6, v0}, Landroid/graphics/Matrix;->postRotate(F)Z
    const/4 v7, 0x1
    move-object v1, p1
    invoke-static/range {v1 .. v7}, Landroid/graphics/Bitmap;->createBitmap(Landroid/graphics/Bitmap;IIIILandroid/graphics/Matrix;Z)Landroid/graphics/Bitmap;
    move-result-object v0
    if-eq p1, v0, :frame_ready
    invoke-virtual {p1}, Landroid/graphics/Bitmap;->recycle()V
    :frame_ready
    move-object p1, v0

    .line 180
    :cond_0
    iget-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->jpegOutputStream:Ljava/io/ByteArrayOutputStream;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->reset()V

    .line 181
    sget-object v0, Landroid/graphics/Bitmap$CompressFormat;->JPEG:Landroid/graphics/Bitmap$CompressFormat;

    iget-object v1, p0, Lkr/pe/eung/livecam/MainActivity;->jpegOutputStream:Ljava/io/ByteArrayOutputStream;

    check-cast v1, Ljava/io/OutputStream;

    const/16 v2, 0x46

    invoke-virtual {p1, v0, v2, v1}, Landroid/graphics/Bitmap;->compress(Landroid/graphics/Bitmap$CompressFormat;ILjava/io/OutputStream;)Z

    .line 182
    invoke-virtual {p1}, Landroid/graphics/Bitmap;->recycle()V

    .line 184
    iget-object p1, p0, Lkr/pe/eung/livecam/MainActivity;->jpegOutputStream:Ljava/io/ByteArrayOutputStream;

    invoke-virtual {p1}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p1

    const-string v0, "toByteArray(...)"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    return-object p1
.end method

.method private final requestCameraPermission()V
    .locals 4

    .line 96
    move-object v0, p0

    check-cast v0, Landroid/app/Activity;

    const/4 v1, 0x1

    new-array v1, v1, [Ljava/lang/String;

    const/4 v2, 0x0

    const-string v3, "android.permission.CAMERA"

    aput-object v3, v1, v2

    const/16 v2, 0x64

    invoke-static {v0, v1, v2}, Landroidx/core/app/ActivityCompat;->requestPermissions(Landroid/app/Activity;[Ljava/lang/String;I)V

    return-void
.end method

.method private final startCamera()V
    .locals 3

    .line 125
    move-object v0, p0

    check-cast v0, Landroid/content/Context;

    invoke-static {v0}, Landroidx/camera/lifecycle/ProcessCameraProvider;->getInstance(Landroid/content/Context;)Lcom/google/common/util/concurrent/ListenableFuture;

    move-result-object v1

    const-string v2, "getInstance(...)"

    invoke-static {v1, v2}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    .line 126
    new-instance v2, Lkr/pe/eung/livecam/MainActivity$$ExternalSyntheticLambda0;

    invoke-direct {v2, v1, p0}, Lkr/pe/eung/livecam/MainActivity$$ExternalSyntheticLambda0;-><init>(Lcom/google/common/util/concurrent/ListenableFuture;Lkr/pe/eung/livecam/MainActivity;)V

    .line 159
    invoke-static {v0}, Landroidx/core/content/ContextCompat;->getMainExecutor(Landroid/content/Context;)Ljava/util/concurrent/Executor;

    move-result-object v0

    .line 126
    invoke-interface {v1, v2, v0}, Lcom/google/common/util/concurrent/ListenableFuture;->addListener(Ljava/lang/Runnable;Ljava/util/concurrent/Executor;)V

    return-void
.end method

.method private static final startCamera$lambda$4(Lcom/google/common/util/concurrent/ListenableFuture;Lkr/pe/eung/livecam/MainActivity;)V
    .locals 6

    const-string v0, "$cameraProviderFuture"

    invoke-static {p0, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    const-string v0, "this$0"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 127
    invoke-interface {p0}, Lcom/google/common/util/concurrent/ListenableFuture;->get()Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroidx/camera/lifecycle/ProcessCameraProvider;

    .line 129
    iget-object v0, p1, Lkr/pe/eung/livecam/MainActivity;->binding:Lkr/pe/eung/livecam/databinding/ActivityMainBinding;

    const-string v1, "binding"

    const/4 v2, 0x0

    if-nez v0, :cond_0

    invoke-static {v1}, Lkotlin/jvm/internal/Intrinsics;->throwUninitializedPropertyAccessException(Ljava/lang/String;)V

    move-object v0, v2

    :cond_0
    iget-object v0, v0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->previewView:Landroidx/camera/view/PreviewView;

    invoke-virtual {v0}, Landroidx/camera/view/PreviewView;->getDisplay()Landroid/view/Display;

    move-result-object v0

    invoke-virtual {v0}, Landroid/view/Display;->getRotation()I

    move-result v0

    .line 131
    new-instance v3, Landroidx/camera/core/Preview$Builder;

    invoke-direct {v3}, Landroidx/camera/core/Preview$Builder;-><init>()V

    .line 132
    sget-object v4, Lkr/pe/eung/livecam/MainActivity;->TARGET_RESOLUTION:Landroid/util/Size;

    invoke-virtual {v3, v4}, Landroidx/camera/core/Preview$Builder;->setTargetResolution(Landroid/util/Size;)Landroidx/camera/core/Preview$Builder;

    move-result-object v3

    .line 133
    invoke-virtual {v3, v0}, Landroidx/camera/core/Preview$Builder;->setTargetRotation(I)Landroidx/camera/core/Preview$Builder;

    move-result-object v3

    .line 134
    invoke-virtual {v3}, Landroidx/camera/core/Preview$Builder;->build()Landroidx/camera/core/Preview;

    move-result-object v3

    .line 135
    iget-object v5, p1, Lkr/pe/eung/livecam/MainActivity;->binding:Lkr/pe/eung/livecam/databinding/ActivityMainBinding;

    if-nez v5, :cond_1

    invoke-static {v1}, Lkotlin/jvm/internal/Intrinsics;->throwUninitializedPropertyAccessException(Ljava/lang/String;)V

    move-object v5, v2

    :cond_1
    iget-object v1, v5, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->previewView:Landroidx/camera/view/PreviewView;

    invoke-virtual {v1}, Landroidx/camera/view/PreviewView;->getSurfaceProvider()Landroidx/camera/core/Preview$SurfaceProvider;

    move-result-object v1

    invoke-virtual {v3, v1}, Landroidx/camera/core/Preview;->setSurfaceProvider(Landroidx/camera/core/Preview$SurfaceProvider;)V

    .line 134
    const-string v1, "also(...)"

    invoke-static {v3, v1}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    .line 138
    new-instance v1, Landroidx/camera/core/ImageAnalysis$Builder;

    invoke-direct {v1}, Landroidx/camera/core/ImageAnalysis$Builder;-><init>()V

    .line 139
    invoke-virtual {v1, v4}, Landroidx/camera/core/ImageAnalysis$Builder;->setTargetResolution(Landroid/util/Size;)Landroidx/camera/core/ImageAnalysis$Builder;

    move-result-object v1

    .line 140
    invoke-virtual {v1, v0}, Landroidx/camera/core/ImageAnalysis$Builder;->setTargetRotation(I)Landroidx/camera/core/ImageAnalysis$Builder;

    move-result-object v0

    const/4 v1, 0x0

    .line 141
    invoke-virtual {v0, v1}, Landroidx/camera/core/ImageAnalysis$Builder;->setBackpressureStrategy(I)Landroidx/camera/core/ImageAnalysis$Builder;

    move-result-object v0

    const/4 v4, 0x1

    .line 142
    invoke-virtual {v0, v4}, Landroidx/camera/core/ImageAnalysis$Builder;->setOutputImageFormat(I)Landroidx/camera/core/ImageAnalysis$Builder;

    move-result-object v0

    .line 143
    invoke-virtual {v0}, Landroidx/camera/core/ImageAnalysis$Builder;->build()Landroidx/camera/core/ImageAnalysis;

    move-result-object v0

    const-string v5, "build(...)"

    invoke-static {v0, v5}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    .line 145
    iget-object v5, p1, Lkr/pe/eung/livecam/MainActivity;->cameraExecutor:Ljava/util/concurrent/ExecutorService;

    if-nez v5, :cond_2

    const-string v5, "cameraExecutor"

    invoke-static {v5}, Lkotlin/jvm/internal/Intrinsics;->throwUninitializedPropertyAccessException(Ljava/lang/String;)V

    goto :goto_0

    :cond_2
    move-object v2, v5

    :goto_0
    check-cast v2, Ljava/util/concurrent/Executor;

    new-instance v5, Lkr/pe/eung/livecam/MainActivity$$ExternalSyntheticLambda3;

    invoke-direct {v5, p1}, Lkr/pe/eung/livecam/MainActivity$$ExternalSyntheticLambda3;-><init>(Lkr/pe/eung/livecam/MainActivity;)V

    invoke-virtual {v0, v2, v5}, Landroidx/camera/core/ImageAnalysis;->setAnalyzer(Ljava/util/concurrent/Executor;Landroidx/camera/core/ImageAnalysis$Analyzer;)V

    .line 154
    :try_start_0
    invoke-virtual {p0}, Landroidx/camera/lifecycle/ProcessCameraProvider;->unbindAll()V

    .line 155
    check-cast p1, Landroidx/lifecycle/LifecycleOwner;

    sget-object v2, Landroidx/camera/core/CameraSelector;->DEFAULT_BACK_CAMERA:Landroidx/camera/core/CameraSelector;

    const/4 v5, 0x2

    new-array v5, v5, [Landroidx/camera/core/UseCase;

    aput-object v3, v5, v1

    aput-object v0, v5, v4

    invoke-virtual {p0, p1, v2, v5}, Landroidx/camera/lifecycle/ProcessCameraProvider;->bindToLifecycle(Landroidx/lifecycle/LifecycleOwner;Landroidx/camera/core/CameraSelector;[Landroidx/camera/core/UseCase;)Landroidx/camera/core/Camera;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    :catch_0
    move-exception p0

    .line 157
    const-string p1, "Use case binding failed"

    check-cast p0, Ljava/lang/Throwable;

    const-string v0, "EKLiveCam"

    invoke-static {v0, p1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :goto_1
    return-void
.end method

.method private static final startCamera$lambda$4$lambda$3(Lkr/pe/eung/livecam/MainActivity;Landroidx/camera/core/ImageProxy;)V
    .locals 2

    :try_start
    iget-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->cloudPublisher:Lkr/pe/eung/livecam/CloudPublisher;
    if-eqz v0, :try_end

    invoke-virtual {v0}, Lkr/pe/eung/livecam/CloudPublisher;->wantsFrame()Z
    move-result v1
    if-eqz v1, :try_end

    invoke-direct {p0, p1}, Lkr/pe/eung/livecam/MainActivity;->processImageProxy(Landroidx/camera/core/ImageProxy;)[B
    move-result-object v1

    invoke-virtual {v0, v1}, Lkr/pe/eung/livecam/CloudPublisher;->offer([B)V
    :try_end
    .catchall {:try_start .. :try_end} :close_frame

    invoke-interface {p1}, Landroidx/camera/core/ImageProxy;->close()V
    return-void

    :close_frame
    move-exception v0
    invoke-interface {p1}, Landroidx/camera/core/ImageProxy;->close()V
    throw v0
.end method

.method private final startStreaming()V
    .locals 2

    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->hasCameraPermission()Z
    move-result v0
    if-nez v0, :start_publisher

    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->requestCameraPermission()V
    return-void

    :start_publisher
    iget-object v1, p0, Lkr/pe/eung/livecam/MainActivity;->binding:Lkr/pe/eung/livecam/databinding/ActivityMainBinding;
    iget-object v1, v1, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->tvHint:Landroid/widget/TextView;
    new-instance v0, Lkr/pe/eung/livecam/CloudPublisher;
    invoke-direct {v0, p0, v1}, Lkr/pe/eung/livecam/CloudPublisher;-><init>(Landroid/app/Activity;Landroid/widget/TextView;)V
    iput-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->cloudPublisher:Lkr/pe/eung/livecam/CloudPublisher;

    const/4 v1, 0x1
    iput-boolean v1, p0, Lkr/pe/eung/livecam/MainActivity;->isStreaming:Z
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->updateUi()V
    invoke-virtual {v0}, Lkr/pe/eung/livecam/CloudPublisher;->start()V
    return-void
.end method

.method private final stopStreaming()V
    .locals 2

    iget-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->cloudPublisher:Lkr/pe/eung/livecam/CloudPublisher;
    const/4 v1, 0x0
    iput-object v1, p0, Lkr/pe/eung/livecam/MainActivity;->cloudPublisher:Lkr/pe/eung/livecam/CloudPublisher;
    iput-boolean v1, p0, Lkr/pe/eung/livecam/MainActivity;->isStreaming:Z
    if-eqz v0, :update

    invoke-virtual {v0}, Lkr/pe/eung/livecam/CloudPublisher;->stop()V

    :update
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->updateUi()V
    return-void
.end method

.method private final updateUi()V
    .locals 5

    iget-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->binding:Lkr/pe/eung/livecam/databinding/ActivityMainBinding;
    iget-boolean v1, p0, Lkr/pe/eung/livecam/MainActivity;->isStreaming:Z
    const/4 v2, 0x0
    if-eqz v1, :apply_hud
    const/16 v2, 0x8

    :apply_hud
    iget-object v3, v0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->headerLayout:Landroid/widget/LinearLayout;
    invoke-virtual {v3, v2}, Landroid/view/View;->setVisibility(I)V
    iget-object v3, v0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->statusOverlay:Landroid/widget/LinearLayout;
    invoke-virtual {v3, v2}, Landroid/view/View;->setVisibility(I)V
    iget-object v3, v0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->previewCard:Lcom/google/android/material/card/MaterialCardView;
    # Keep the camera surface attached while streaming.
    const/high16 v4, 0x3f800000
    if-eqz v1, :set_preview_alpha
    const/4 v4, 0x0

    :set_preview_alpha
    invoke-virtual {v3, v4}, Landroid/view/View;->setAlpha(F)V
    if-nez v1, :done

    iget-object v3, v0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->tvHint:Landroid/widget/TextView;
    sget v4, Lkr/pe/eung/livecam/R$string;->hint_toggle:I
    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setText(I)V
    iget-object v3, v0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->tvStatus:Landroid/widget/TextView;
    invoke-static {}, Lkr/pe/eung/livecam/CloudPublisher;->standbyText()Ljava/lang/String;
    move-result-object v4
    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    :done
    return-void
.end method


# virtual methods
.method public dispatchKeyEvent(Landroid/view/KeyEvent;)Z
    .locals 2

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getKeyCode()I
    move-result v0

    const/16 v1, 0x42
    if-eq v0, v1, :single_tap

    # Keep the existing alternate question key during a live session.
    const/16 v1, 0x53
    if-ne v0, v1, :delegate
    iget-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->cloudPublisher:Lkr/pe/eung/livecam/CloudPublisher;
    if-eqz v0, :delegate
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I
    move-result v0
    const/4 v1, 0x1
    if-ne v0, v1, :handled
    invoke-virtual {p1}, Landroid/view/KeyEvent;->isCanceled()Z
    move-result v0
    if-nez v0, :handled
    goto :tap

    :single_tap
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I
    move-result v0
    if-nez v0, :handled
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getRepeatCount()I
    move-result v0
    if-nez v0, :handled

    :tap
    iget-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->cloudPublisher:Lkr/pe/eung/livecam/CloudPublisher;
    if-eqz v0, :start_streaming
    invoke-virtual {v0}, Lkr/pe/eung/livecam/CloudPublisher;->toggleQuestion()V
    goto :handled

    :start_streaming
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->startStreaming()V

    :handled
    const/4 v0, 0x1
    return v0

    :delegate
    invoke-super {p0, p1}, Landroidx/appcompat/app/AppCompatActivity;->dispatchKeyEvent(Landroid/view/KeyEvent;)Z
    move-result v0
    return v0
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 1

    .line 50
    invoke-super {p0, p1}, Landroidx/appcompat/app/AppCompatActivity;->onCreate(Landroid/os/Bundle;)V

    .line 51
    invoke-virtual {p0}, Lkr/pe/eung/livecam/MainActivity;->getLayoutInflater()Landroid/view/LayoutInflater;

    move-result-object p1

    invoke-static {p1}, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->inflate(Landroid/view/LayoutInflater;)Lkr/pe/eung/livecam/databinding/ActivityMainBinding;

    move-result-object p1

    const-string v0, "inflate(...)"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    iput-object p1, p0, Lkr/pe/eung/livecam/MainActivity;->binding:Lkr/pe/eung/livecam/databinding/ActivityMainBinding;

    if-nez p1, :cond_0

    .line 52
    const-string p1, "binding"

    invoke-static {p1}, Lkotlin/jvm/internal/Intrinsics;->throwUninitializedPropertyAccessException(Ljava/lang/String;)V

    const/4 p1, 0x0

    :cond_0
    invoke-virtual {p1}, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->getRoot()Landroidx/constraintlayout/widget/ConstraintLayout;

    move-result-object p1

    check-cast p1, Landroid/view/View;

    invoke-virtual {p0, p1}, Lkr/pe/eung/livecam/MainActivity;->setContentView(Landroid/view/View;)V

    .line 54
    invoke-virtual {p0}, Lkr/pe/eung/livecam/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object p1

    const/16 v0, 0x80

    invoke-virtual {p1, v0}, Landroid/view/Window;->addFlags(I)V

    .line 55
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->hideSystemUi()V

    .line 57
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object p1

    const-string v0, "newSingleThreadExecutor(...)"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    iput-object p1, p0, Lkr/pe/eung/livecam/MainActivity;->cameraExecutor:Ljava/util/concurrent/ExecutorService;

    .line 59
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->hasCameraPermission()Z

    move-result p1

    if-eqz p1, :cond_1

    .line 60
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->startCamera()V

    goto :goto_0

    .line 62
    :cond_1
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->requestCameraPermission()V

    .line 65
    :goto_0
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->updateUi()V

    return-void
.end method

.method public onRequestPermissionsResult(I[Ljava/lang/String;[I)V
    .locals 1

    invoke-super {p0, p1, p2, p3}, Landroidx/appcompat/app/AppCompatActivity;->onRequestPermissionsResult(I[Ljava/lang/String;[I)V
    const/16 v0, 0x197
    if-ne p1, v0, :camera_result

    iget-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->cloudPublisher:Lkr/pe/eung/livecam/CloudPublisher;
    if-eqz v0, :done
    invoke-virtual {v0}, Lkr/pe/eung/livecam/CloudPublisher;->microphonePermissionResult()V
    goto :done

    :camera_result
    const/16 v0, 0x64
    if-ne p1, v0, :done

    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->hasCameraPermission()Z
    move-result v0
    if-eqz v0, :done

    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->startCamera()V

    :done
    return-void
.end method

.method protected onStop()V
    .locals 0

    invoke-super {p0}, Landroidx/appcompat/app/AppCompatActivity;->onStop()V
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->stopStreaming()V
    return-void
.end method

.method protected onDestroy()V
    .locals 1

    .line 84
    invoke-super {p0}, Landroidx/appcompat/app/AppCompatActivity;->onDestroy()V

    .line 85
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->stopStreaming()V

    .line 86
    iget-object v0, p0, Lkr/pe/eung/livecam/MainActivity;->cameraExecutor:Ljava/util/concurrent/ExecutorService;

    if-nez v0, :cond_0

    const-string v0, "cameraExecutor"

    invoke-static {v0}, Lkotlin/jvm/internal/Intrinsics;->throwUninitializedPropertyAccessException(Ljava/lang/String;)V

    const/4 v0, 0x0

    :cond_0
    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdown()V

    return-void
.end method

.method protected onResume()V
    .locals 1

    .line 77
    invoke-super {p0}, Landroidx/appcompat/app/AppCompatActivity;->onResume()V

    .line 78
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->hasCameraPermission()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 79
    invoke-direct {p0}, Lkr/pe/eung/livecam/MainActivity;->updateUi()V

    :cond_0
    return-void
.end method
