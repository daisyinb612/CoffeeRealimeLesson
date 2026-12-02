.class public final Lkr/pe/eung/livecam/MjpegServer;
.super Lfi/iki/elonen/NanoHTTPD;
.source "MjpegServer.kt"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lkr/pe/eung/livecam/MjpegServer$Companion;,
        Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;
    }
.end annotation

.annotation system Ldalvik/annotation/SourceDebugExtension;
    value = "SMAP\nMjpegServer.kt\nKotlin\n*S Kotlin\n*F\n+ 1 MjpegServer.kt\nkr/pe/eung/livecam/MjpegServer\n+ 2 fake.kt\nkotlin/jvm/internal/FakeKt\n*L\n1#1,164:1\n1#2:165\n*E\n"
.end annotation

.annotation runtime Lkotlin/Metadata;
    d1 = {
        "\u00008\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0008\n\u0000\n\u0002\u0018\u0002\n\u0002\u0010\u0002\n\u0002\u0008\u0002\n\u0002\u0010\u0012\n\u0000\n\u0002\u0018\u0002\n\u0002\u0008\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0008\u0005\u0018\u0000 \u00142\u00020\u0001:\u0002\u0014\u0015B!\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0012\u0010\u0004\u001a\u000e\u0012\u0004\u0012\u00020\u0003\u0012\u0004\u0012\u00020\u00060\u0005\u00a2\u0006\u0002\u0010\u0007J\u000e\u0010\u000c\u001a\u00020\u00062\u0006\u0010\r\u001a\u00020\tJ\u0010\u0010\u000e\u001a\u00020\u000f2\u0006\u0010\u0010\u001a\u00020\u0011H\u0016J\u0010\u0010\u0012\u001a\u00020\u000f2\u0006\u0010\u0010\u001a\u00020\u0011H\u0002J\u0008\u0010\u0013\u001a\u00020\u000fH\u0002R\u0010\u0010\u0008\u001a\u0004\u0018\u00010\tX\u0082\u000e\u00a2\u0006\u0002\n\u0000R\u001a\u0010\u0004\u001a\u000e\u0012\u0004\u0012\u00020\u0003\u0012\u0004\u0012\u00020\u00060\u0005X\u0082\u0004\u00a2\u0006\u0002\n\u0000R\u000e\u0010\n\u001a\u00020\u000bX\u0082\u0004\u00a2\u0006\u0002\n\u0000\u00a8\u0006\u0016"
    }
    d2 = {
        "Lkr/pe/eung/livecam/MjpegServer;",
        "Lfi/iki/elonen/NanoHTTPD;",
        "port",
        "",
        "onViewerCountChanged",
        "Lkotlin/Function1;",
        "",
        "(ILkotlin/jvm/functions/Function1;)V",
        "latestFrame",
        "",
        "viewerCount",
        "Ljava/util/concurrent/atomic/AtomicInteger;",
        "pushFrame",
        "jpegBytes",
        "serve",
        "Lfi/iki/elonen/NanoHTTPD$Response;",
        "session",
        "Lfi/iki/elonen/NanoHTTPD$IHTTPSession;",
        "serveMjpeg",
        "serveStatus",
        "Companion",
        "MjpegInputStream",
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
.field private static final BOUNDARY:Ljava/lang/String; = "EKLiveCamFrame"

.field public static final Companion:Lkr/pe/eung/livecam/MjpegServer$Companion;

.field private static final FRAME_QUEUE_SIZE:I = 0x2

.field private static final JPEG_QUALITY:I = 0x46

.field private static final MAX_VIEWERS:I = 0x5

.field private static final TAG:Ljava/lang/String; = "MjpegServer"


# instance fields
.field private volatile latestFrame:[B

.field private final onViewerCountChanged:Lkotlin/jvm/functions/Function1;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Lkotlin/jvm/functions/Function1<",
            "Ljava/lang/Integer;",
            "Lkotlin/Unit;",
            ">;"
        }
    .end annotation
.end field

.field private final viewerCount:Ljava/util/concurrent/atomic/AtomicInteger;


# direct methods
.method public static synthetic $r8$lambda$R1D3g6vbRTviqvth5uaHVk-Nolg(Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;Lkr/pe/eung/livecam/MjpegServer;)V
    .locals 0

    invoke-static {p0, p1}, Lkr/pe/eung/livecam/MjpegServer;->serveMjpeg$lambda$0(Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;Lkr/pe/eung/livecam/MjpegServer;)V

    return-void
.end method

.method static constructor <clinit>()V
    .locals 2

    new-instance v0, Lkr/pe/eung/livecam/MjpegServer$Companion;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Lkr/pe/eung/livecam/MjpegServer$Companion;-><init>(Lkotlin/jvm/internal/DefaultConstructorMarker;)V

    sput-object v0, Lkr/pe/eung/livecam/MjpegServer;->Companion:Lkr/pe/eung/livecam/MjpegServer$Companion;

    return-void
.end method

.method public constructor <init>(ILkotlin/jvm/functions/Function1;)V
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(I",
            "Lkotlin/jvm/functions/Function1<",
            "-",
            "Ljava/lang/Integer;",
            "Lkotlin/Unit;",
            ">;)V"
        }
    .end annotation

    const-string v0, "onViewerCountChanged"

    invoke-static {p2, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 19
    invoke-direct {p0, p1}, Lfi/iki/elonen/NanoHTTPD;-><init>(I)V

    .line 18
    iput-object p2, p0, Lkr/pe/eung/livecam/MjpegServer;->onViewerCountChanged:Lkotlin/jvm/functions/Function1;

    .line 33
    new-instance p1, Ljava/util/concurrent/atomic/AtomicInteger;

    const/4 p2, 0x0

    invoke-direct {p1, p2}, Ljava/util/concurrent/atomic/AtomicInteger;-><init>(I)V

    iput-object p1, p0, Lkr/pe/eung/livecam/MjpegServer;->viewerCount:Ljava/util/concurrent/atomic/AtomicInteger;

    return-void
.end method

.method private final serveMjpeg(Lfi/iki/elonen/NanoHTTPD$IHTTPSession;)Lfi/iki/elonen/NanoHTTPD$Response;
    .locals 2

    .line 56
    iget-object p1, p0, Lkr/pe/eung/livecam/MjpegServer;->viewerCount:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {p1}, Ljava/util/concurrent/atomic/AtomicInteger;->get()I

    move-result p1

    const/4 v0, 0x5

    if-lt p1, v0, :cond_0

    .line 58
    sget-object p1, Lfi/iki/elonen/NanoHTTPD$Response$Status;->SERVICE_UNAVAILABLE:Lfi/iki/elonen/NanoHTTPD$Response$Status;

    check-cast p1, Lfi/iki/elonen/NanoHTTPD$Response$IStatus;

    .line 59
    const-string v0, "text/plain"

    .line 60
    const-string v1, "Max viewers reached (5)"

    .line 57
    invoke-static {p1, v0, v1}, Lfi/iki/elonen/NanoHTTPD;->newFixedLengthResponse(Lfi/iki/elonen/NanoHTTPD$Response$IStatus;Ljava/lang/String;Ljava/lang/String;)Lfi/iki/elonen/NanoHTTPD$Response;

    move-result-object p1

    const-string v0, "newFixedLengthResponse(...)"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    return-object p1

    .line 64
    :cond_0
    iget-object p1, p0, Lkr/pe/eung/livecam/MjpegServer;->viewerCount:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {p1}, Ljava/util/concurrent/atomic/AtomicInteger;->incrementAndGet()I

    move-result p1

    .line 65
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer;->onViewerCountChanged:Lkotlin/jvm/functions/Function1;

    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-interface {v0, v1}, Lkotlin/jvm/functions/Function1;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 66
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "Viewer connected. Total: "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v0, "MjpegServer"

    invoke-static {v0, p1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 69
    new-instance p1, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;

    invoke-direct {p1, p0}, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;-><init>(Lkr/pe/eung/livecam/MjpegServer;)V

    .line 72
    new-instance v0, Ljava/lang/Thread;

    .line 92
    new-instance v1, Lkr/pe/eung/livecam/MjpegServer$$ExternalSyntheticLambda0;

    invoke-direct {v1, p1, p0}, Lkr/pe/eung/livecam/MjpegServer$$ExternalSyntheticLambda0;-><init>(Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;Lkr/pe/eung/livecam/MjpegServer;)V

    .line 72
    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    const/4 v1, 0x1

    .line 92
    invoke-virtual {v0, v1}, Ljava/lang/Thread;->setDaemon(Z)V

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 95
    sget-object v0, Lfi/iki/elonen/NanoHTTPD$Response$Status;->OK:Lfi/iki/elonen/NanoHTTPD$Response$Status;

    check-cast v0, Lfi/iki/elonen/NanoHTTPD$Response$IStatus;

    .line 96
    const-string v1, "multipart/x-mixed-replace; boundary=EKLiveCamFrame"

    .line 97
    check-cast p1, Ljava/io/InputStream;

    .line 94
    invoke-static {v0, v1, p1}, Lfi/iki/elonen/NanoHTTPD;->newChunkedResponse(Lfi/iki/elonen/NanoHTTPD$Response$IStatus;Ljava/lang/String;Ljava/io/InputStream;)Lfi/iki/elonen/NanoHTTPD$Response;

    move-result-object p1

    const-string v0, "newChunkedResponse(...)"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    return-object p1
.end method

.method private static final serveMjpeg$lambda$0(Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;Lkr/pe/eung/livecam/MjpegServer;)V
    .locals 4

    const-string v0, "Viewer disconnected. Total: "

    const-string v1, "MjpegServer"

    const-string v2, "$inputStream"

    invoke-static {p0, v2}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    const-string v2, "this$0"

    invoke-static {p1, v2}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 74
    :goto_0
    :try_start_0
    invoke-virtual {p0}, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->isClosed()Z

    move-result v2

    if-nez v2, :cond_1

    .line 75
    iget-object v2, p1, Lkr/pe/eung/livecam/MjpegServer;->latestFrame:[B
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v2, :cond_0

    .line 78
    :try_start_1
    invoke-virtual {p0, v2}, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->writeFrame([B)V
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_0
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_1} :catch_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :cond_0
    const-wide/16 v2, 0x42

    .line 83
    :try_start_2
    invoke-static {v2, v3}, Ljava/lang/Thread;->sleep(J)V
    :try_end_2
    .catch Ljava/lang/InterruptedException; {:try_start_2 .. :try_end_2} :catch_1
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_0

    .line 88
    :catch_0
    :cond_1
    iget-object p0, p1, Lkr/pe/eung/livecam/MjpegServer;->viewerCount:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {p0}, Ljava/util/concurrent/atomic/AtomicInteger;->decrementAndGet()I

    move-result p0

    .line 89
    iget-object p1, p1, Lkr/pe/eung/livecam/MjpegServer;->onViewerCountChanged:Lkotlin/jvm/functions/Function1;

    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-interface {p1, v2}, Lkotlin/jvm/functions/Function1;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 90
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    :goto_1
    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v1, p0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_2

    :catchall_0
    move-exception p0

    goto :goto_3

    .line 86
    :catch_1
    :try_start_3
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 88
    iget-object p0, p1, Lkr/pe/eung/livecam/MjpegServer;->viewerCount:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {p0}, Ljava/util/concurrent/atomic/AtomicInteger;->decrementAndGet()I

    move-result p0

    .line 89
    iget-object p1, p1, Lkr/pe/eung/livecam/MjpegServer;->onViewerCountChanged:Lkotlin/jvm/functions/Function1;

    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-interface {p1, v2}, Lkotlin/jvm/functions/Function1;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 90
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    goto :goto_1

    :goto_2
    return-void

    .line 88
    :goto_3
    iget-object v2, p1, Lkr/pe/eung/livecam/MjpegServer;->viewerCount:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v2}, Ljava/util/concurrent/atomic/AtomicInteger;->decrementAndGet()I

    move-result v2

    .line 89
    iget-object p1, p1, Lkr/pe/eung/livecam/MjpegServer;->onViewerCountChanged:Lkotlin/jvm/functions/Function1;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-interface {p1, v3}, Lkotlin/jvm/functions/Function1;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 90
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v1, p1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    throw p0
.end method

.method private final serveStatus()Lfi/iki/elonen/NanoHTTPD$Response;
    .locals 3

    .line 51
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "EK LiveCam | Viewers: "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v1, p0, Lkr/pe/eung/livecam/MjpegServer;->viewerCount:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v1}, Ljava/util/concurrent/atomic/AtomicInteger;->get()I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " | OK"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 52
    sget-object v1, Lfi/iki/elonen/NanoHTTPD$Response$Status;->OK:Lfi/iki/elonen/NanoHTTPD$Response$Status;

    check-cast v1, Lfi/iki/elonen/NanoHTTPD$Response$IStatus;

    const-string v2, "text/plain"

    invoke-static {v1, v2, v0}, Lfi/iki/elonen/NanoHTTPD;->newFixedLengthResponse(Lfi/iki/elonen/NanoHTTPD$Response$IStatus;Ljava/lang/String;Ljava/lang/String;)Lfi/iki/elonen/NanoHTTPD$Response;

    move-result-object v0

    const-string v1, "newFixedLengthResponse(...)"

    invoke-static {v0, v1}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    return-object v0
.end method


# virtual methods
.method public final pushFrame([B)V
    .locals 1

    const-string v0, "jpegBytes"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 38
    iput-object p1, p0, Lkr/pe/eung/livecam/MjpegServer;->latestFrame:[B

    return-void
.end method

.method public serve(Lfi/iki/elonen/NanoHTTPD$IHTTPSession;)Lfi/iki/elonen/NanoHTTPD$Response;
    .locals 2

    const-string v0, "session"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 44
    invoke-interface {p1}, Lfi/iki/elonen/NanoHTTPD$IHTTPSession;->getUri()Ljava/lang/String;

    move-result-object v0

    .line 45
    const-string v1, "/status"

    invoke-static {v0, v1}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-direct {p0}, Lkr/pe/eung/livecam/MjpegServer;->serveStatus()Lfi/iki/elonen/NanoHTTPD$Response;

    move-result-object p1

    goto :goto_0

    .line 46
    :cond_0
    invoke-direct {p0, p1}, Lkr/pe/eung/livecam/MjpegServer;->serveMjpeg(Lfi/iki/elonen/NanoHTTPD$IHTTPSession;)Lfi/iki/elonen/NanoHTTPD$Response;

    move-result-object p1

    :goto_0
    return-object p1
.end method
