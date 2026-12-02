.class public final Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;
.super Ljava/io/InputStream;
.source "MjpegServer.kt"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lkr/pe/eung/livecam/MjpegServer;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x11
    name = "MjpegInputStream"
.end annotation

.annotation runtime Lkotlin/Metadata;
    d1 = {
        "\u0000.\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0008\u0002\n\u0002\u0010\u0012\n\u0000\n\u0002\u0010\u0008\n\u0000\n\u0002\u0010\u000b\n\u0002\u0008\u0004\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0002\n\u0002\u0008\u0007\u0008\u0086\u0004\u0018\u00002\u00020\u0001B\u0005\u00a2\u0006\u0002\u0010\u0002J\u0008\u0010\u000e\u001a\u00020\u000fH\u0016J\u0008\u0010\u0010\u001a\u00020\u0006H\u0016J \u0010\u0010\u001a\u00020\u00062\u0006\u0010\u0011\u001a\u00020\u00042\u0006\u0010\u0012\u001a\u00020\u00062\u0006\u0010\u0013\u001a\u00020\u0006H\u0016J\u000e\u0010\u0014\u001a\u00020\u000f2\u0006\u0010\u0015\u001a\u00020\u0004R\u000e\u0010\u0003\u001a\u00020\u0004X\u0082\u000e\u00a2\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0006X\u0082\u000e\u00a2\u0006\u0002\n\u0000R\u001a\u0010\u0007\u001a\u00020\u0008X\u0086\u000e\u00a2\u0006\u000e\n\u0000\u001a\u0004\u0008\u0007\u0010\t\"\u0004\u0008\n\u0010\u000bR\u0014\u0010\u000c\u001a\u0008\u0012\u0004\u0012\u00020\u00040\rX\u0082\u0004\u00a2\u0006\u0002\n\u0000\u00a8\u0006\u0016"
    }
    d2 = {
        "Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;",
        "Ljava/io/InputStream;",
        "(Lkr/pe/eung/livecam/MjpegServer;)V",
        "buffer",
        "",
        "bufferPos",
        "",
        "isClosed",
        "",
        "()Z",
        "setClosed",
        "(Z)V",
        "queue",
        "Ljava/util/concurrent/ArrayBlockingQueue;",
        "close",
        "",
        "read",
        "b",
        "off",
        "len",
        "writeFrame",
        "jpegBytes",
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


# instance fields
.field private volatile buffer:[B

.field private bufferPos:I

.field private volatile isClosed:Z

.field private final queue:Ljava/util/concurrent/ArrayBlockingQueue;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ArrayBlockingQueue<",
            "[B>;"
        }
    .end annotation
.end field

.field final synthetic this$0:Lkr/pe/eung/livecam/MjpegServer;


# direct methods
.method public constructor <init>(Lkr/pe/eung/livecam/MjpegServer;)V
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 103
    iput-object p1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->this$0:Lkr/pe/eung/livecam/MjpegServer;

    invoke-direct {p0}, Ljava/io/InputStream;-><init>()V

    .line 108
    new-instance p1, Ljava/util/concurrent/ArrayBlockingQueue;

    const/4 v0, 0x2

    invoke-direct {p1, v0}, Ljava/util/concurrent/ArrayBlockingQueue;-><init>(I)V

    iput-object p1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->queue:Ljava/util/concurrent/ArrayBlockingQueue;

    const/4 p1, 0x0

    .line 111
    new-array p1, p1, [B

    iput-object p1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->buffer:[B

    return-void
.end method


# virtual methods
.method public close()V
    .locals 1

    const/4 v0, 0x1

    .line 159
    iput-boolean v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->isClosed:Z

    .line 160
    invoke-super {p0}, Ljava/io/InputStream;->close()V

    return-void
.end method

.method public final isClosed()Z
    .locals 1

    .line 106
    iget-boolean v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->isClosed:Z

    return v0
.end method

.method public read()I
    .locals 5

    .line 126
    iget-boolean v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->isClosed:Z

    const/4 v1, -0x1

    if-eqz v0, :cond_0

    return v1

    .line 127
    :cond_0
    iget v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    iget-object v2, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->buffer:[B

    array-length v2, v2

    if-lt v0, v2, :cond_2

    .line 130
    :try_start_0
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->queue:Ljava/util/concurrent/ArrayBlockingQueue;

    sget-object v2, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v3, 0x1f4

    invoke-virtual {v0, v3, v4, v2}, Ljava/util/concurrent/ArrayBlockingQueue;->poll(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [B

    if-nez v0, :cond_1

    invoke-virtual {p0}, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->read()I

    move-result v0
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    return v0

    .line 129
    :cond_1
    iput-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->buffer:[B

    const/4 v0, 0x0

    .line 135
    iput v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    goto :goto_0

    .line 132
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    return v1

    .line 137
    :cond_2
    :goto_0
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->buffer:[B

    iget v1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    add-int/lit8 v2, v1, 0x1

    iput v2, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    aget-byte v0, v0, v1

    and-int/lit16 v0, v0, 0xff

    return v0
.end method

.method public read([BII)I
    .locals 5

    const-string v0, "b"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 141
    iget-boolean v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->isClosed:Z

    const/4 v1, -0x1

    if-eqz v0, :cond_0

    return v1

    .line 142
    :cond_0
    iget v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    iget-object v2, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->buffer:[B

    array-length v2, v2

    if-lt v0, v2, :cond_2

    .line 144
    :try_start_0
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->queue:Ljava/util/concurrent/ArrayBlockingQueue;

    sget-object v2, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v3, 0x1f4

    invoke-virtual {v0, v3, v4, v2}, Ljava/util/concurrent/ArrayBlockingQueue;->poll(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [B
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    const/4 v1, 0x0

    if-nez v0, :cond_1

    return v1

    .line 143
    :cond_1
    iput-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->buffer:[B

    .line 149
    iput v1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    goto :goto_0

    .line 146
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Thread;->interrupt()V

    return v1

    .line 151
    :cond_2
    :goto_0
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->buffer:[B

    array-length v0, v0

    iget v1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    sub-int/2addr v0, v1

    .line 152
    invoke-static {p3, v0}, Ljava/lang/Math;->min(II)I

    move-result p3

    .line 153
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->buffer:[B

    iget v1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    invoke-static {v0, v1, p1, p2, p3}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 154
    iget p1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    add-int/2addr p1, p3

    iput p1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->bufferPos:I

    return p3
.end method

.method public final setClosed(Z)V
    .locals 0

    .line 106
    iput-boolean p1, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->isClosed:Z

    return-void
.end method

.method public final writeFrame([B)V
    .locals 3

    const-string v0, "jpegBytes"

    invoke-static {p1, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 115
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "--EKLiveCamFrame\r\nContent-Type: image/jpeg\r\nContent-Length: "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    array-length v1, p1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "\r\n\r\n"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 117
    sget-object v1, Lkotlin/text/Charsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v0, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v0

    const-string v1, "getBytes(...)"

    invoke-static {v0, v1}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    invoke-static {v0, p1}, Lkotlin/collections/ArraysKt;->plus([B[B)[B

    move-result-object p1

    sget-object v0, Lkotlin/text/Charsets;->UTF_8:Ljava/nio/charset/Charset;

    const-string v2, "\r\n"

    invoke-virtual {v2, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v0

    invoke-static {v0, v1}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V

    invoke-static {p1, v0}, Lkotlin/collections/ArraysKt;->plus([B[B)[B

    move-result-object p1

    .line 119
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->queue:Ljava/util/concurrent/ArrayBlockingQueue;

    invoke-virtual {v0}, Ljava/util/concurrent/ArrayBlockingQueue;->size()I

    move-result v0

    const/4 v1, 0x2

    if-lt v0, v1, :cond_0

    .line 120
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->queue:Ljava/util/concurrent/ArrayBlockingQueue;

    invoke-virtual {v0}, Ljava/util/concurrent/ArrayBlockingQueue;->poll()Ljava/lang/Object;

    .line 122
    :cond_0
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;->queue:Ljava/util/concurrent/ArrayBlockingQueue;

    invoke-virtual {v0, p1}, Ljava/util/concurrent/ArrayBlockingQueue;->offer(Ljava/lang/Object;)Z

    return-void
.end method
