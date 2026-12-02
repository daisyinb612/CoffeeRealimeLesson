.class public final synthetic Lkr/pe/eung/livecam/MjpegServer$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;

.field public final synthetic f$1:Lkr/pe/eung/livecam/MjpegServer;


# direct methods
.method public synthetic constructor <init>(Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;Lkr/pe/eung/livecam/MjpegServer;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lkr/pe/eung/livecam/MjpegServer$$ExternalSyntheticLambda0;->f$0:Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;

    iput-object p2, p0, Lkr/pe/eung/livecam/MjpegServer$$ExternalSyntheticLambda0;->f$1:Lkr/pe/eung/livecam/MjpegServer;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 2

    .line 0
    iget-object v0, p0, Lkr/pe/eung/livecam/MjpegServer$$ExternalSyntheticLambda0;->f$0:Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;

    iget-object v1, p0, Lkr/pe/eung/livecam/MjpegServer$$ExternalSyntheticLambda0;->f$1:Lkr/pe/eung/livecam/MjpegServer;

    invoke-static {v0, v1}, Lkr/pe/eung/livecam/MjpegServer;->$r8$lambda$R1D3g6vbRTviqvth5uaHVk-Nolg(Lkr/pe/eung/livecam/MjpegServer$MjpegInputStream;Lkr/pe/eung/livecam/MjpegServer;)V

    return-void
.end method
