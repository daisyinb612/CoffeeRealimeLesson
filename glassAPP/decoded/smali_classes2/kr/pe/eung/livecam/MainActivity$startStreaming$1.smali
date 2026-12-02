.class final Lkr/pe/eung/livecam/MainActivity$startStreaming$1;
.super Lkotlin/jvm/internal/Lambda;
.source "MainActivity.kt"

# interfaces
.implements Lkotlin/jvm/functions/Function1;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lkr/pe/eung/livecam/MainActivity;->startStreaming()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Lkotlin/jvm/internal/Lambda;",
        "Lkotlin/jvm/functions/Function1<",
        "Ljava/lang/Integer;",
        "Lkotlin/Unit;",
        ">;"
    }
.end annotation

.annotation runtime Lkotlin/Metadata;
    d1 = {
        "\u0000\u000e\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\u0008\n\u0000\u0010\u0000\u001a\u00020\u00012\u0006\u0010\u0002\u001a\u00020\u0003H\n\u00a2\u0006\u0002\u0008\u0004"
    }
    d2 = {
        "<anonymous>",
        "",
        "count",
        "",
        "invoke"
    }
    k = 0x3
    mv = {
        0x1,
        0x9,
        0x0
    }
    xi = 0x30
.end annotation


# instance fields
.field final synthetic this$0:Lkr/pe/eung/livecam/MainActivity;


# direct methods
.method public static synthetic $r8$lambda$w66KTSos7MVpeI8ir_VdG68vZZw(Lkr/pe/eung/livecam/MainActivity;I)V
    .locals 0

    invoke-static {p0, p1}, Lkr/pe/eung/livecam/MainActivity$startStreaming$1;->invoke$lambda$0(Lkr/pe/eung/livecam/MainActivity;I)V

    return-void
.end method

.method constructor <init>(Lkr/pe/eung/livecam/MainActivity;)V
    .locals 0

    iput-object p1, p0, Lkr/pe/eung/livecam/MainActivity$startStreaming$1;->this$0:Lkr/pe/eung/livecam/MainActivity;

    const/4 p1, 0x1

    invoke-direct {p0, p1}, Lkotlin/jvm/internal/Lambda;-><init>(I)V

    return-void
.end method

.method private static final invoke$lambda$0(Lkr/pe/eung/livecam/MainActivity;I)V
    .locals 2

    const-string v0, "this$0"

    invoke-static {p0, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V

    .line 192
    invoke-static {p0}, Lkr/pe/eung/livecam/MainActivity;->access$getBinding$p(Lkr/pe/eung/livecam/MainActivity;)Lkr/pe/eung/livecam/databinding/ActivityMainBinding;

    move-result-object v0

    if-nez v0, :cond_0

    const-string v0, "binding"

    invoke-static {v0}, Lkotlin/jvm/internal/Intrinsics;->throwUninitializedPropertyAccessException(Ljava/lang/String;)V

    const/4 v0, 0x0

    :cond_0
    iget-object v0, v0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->tvViewers:Landroid/widget/TextView;

    sget v1, Lkr/pe/eung/livecam/R$string;->viewers_count:I

    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p1

    filled-new-array {p1}, [Ljava/lang/Object;

    move-result-object p1

    invoke-virtual {p0, v1, p1}, Lkr/pe/eung/livecam/MainActivity;->getString(I[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    check-cast p0, Ljava/lang/CharSequence;

    invoke-virtual {v0, p0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method


# virtual methods
.method public bridge synthetic invoke(Ljava/lang/Object;)Ljava/lang/Object;
    .locals 0

    .line 191
    check-cast p1, Ljava/lang/Number;

    invoke-virtual {p1}, Ljava/lang/Number;->intValue()I

    move-result p1

    invoke-virtual {p0, p1}, Lkr/pe/eung/livecam/MainActivity$startStreaming$1;->invoke(I)V

    sget-object p1, Lkotlin/Unit;->INSTANCE:Lkotlin/Unit;

    return-object p1
.end method

.method public final invoke(I)V
    .locals 2

    .line 192
    iget-object v0, p0, Lkr/pe/eung/livecam/MainActivity$startStreaming$1;->this$0:Lkr/pe/eung/livecam/MainActivity;

    new-instance v1, Lkr/pe/eung/livecam/MainActivity$startStreaming$1$$ExternalSyntheticLambda0;

    invoke-direct {v1, v0, p1}, Lkr/pe/eung/livecam/MainActivity$startStreaming$1$$ExternalSyntheticLambda0;-><init>(Lkr/pe/eung/livecam/MainActivity;I)V

    invoke-virtual {v0, v1}, Lkr/pe/eung/livecam/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void
.end method
