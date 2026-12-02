.class public final Lkr/pe/eung/livecam/databinding/ActivityMainBinding;
.super Ljava/lang/Object;
.source "ActivityMainBinding.java"

# interfaces
.implements Landroidx/viewbinding/ViewBinding;


# instance fields
.field public final headerLayout:Landroid/widget/LinearLayout;

.field public final liveBadge:Landroid/widget/LinearLayout;

.field public final previewCard:Lcom/google/android/material/card/MaterialCardView;

.field public final previewView:Landroidx/camera/view/PreviewView;

.field private final rootView:Landroidx/constraintlayout/widget/ConstraintLayout;

.field public final statusOverlay:Landroid/widget/LinearLayout;

.field public final tvHint:Landroid/widget/TextView;

.field public final tvLogo:Landroid/widget/TextView;

.field public final tvStatus:Landroid/widget/TextView;

.field public final tvUrl:Landroid/widget/TextView;

.field public final tvViewers:Landroid/widget/TextView;


# direct methods
.method private constructor <init>(Landroidx/constraintlayout/widget/ConstraintLayout;Landroid/widget/LinearLayout;Landroid/widget/LinearLayout;Lcom/google/android/material/card/MaterialCardView;Landroidx/camera/view/PreviewView;Landroid/widget/LinearLayout;Landroid/widget/TextView;Landroid/widget/TextView;Landroid/widget/TextView;Landroid/widget/TextView;Landroid/widget/TextView;)V
    .locals 0

    .line 59
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 60
    iput-object p1, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->rootView:Landroidx/constraintlayout/widget/ConstraintLayout;

    .line 61
    iput-object p2, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->headerLayout:Landroid/widget/LinearLayout;

    .line 62
    iput-object p3, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->liveBadge:Landroid/widget/LinearLayout;

    .line 63
    iput-object p4, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->previewCard:Lcom/google/android/material/card/MaterialCardView;

    .line 64
    iput-object p5, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->previewView:Landroidx/camera/view/PreviewView;

    .line 65
    iput-object p6, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->statusOverlay:Landroid/widget/LinearLayout;

    .line 66
    iput-object p7, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->tvHint:Landroid/widget/TextView;

    .line 67
    iput-object p8, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->tvLogo:Landroid/widget/TextView;

    .line 68
    iput-object p9, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->tvStatus:Landroid/widget/TextView;

    .line 69
    iput-object p10, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->tvUrl:Landroid/widget/TextView;

    .line 70
    iput-object p11, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->tvViewers:Landroid/widget/TextView;

    return-void
.end method

.method public static bind(Landroid/view/View;)Lkr/pe/eung/livecam/databinding/ActivityMainBinding;
    .locals 14

    .line 100
    sget v0, Lkr/pe/eung/livecam/R$id;->headerLayout:I

    .line 101
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v4, v1

    check-cast v4, Landroid/widget/LinearLayout;

    if-eqz v4, :cond_0

    .line 106
    sget v0, Lkr/pe/eung/livecam/R$id;->liveBadge:I

    .line 107
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v5, v1

    check-cast v5, Landroid/widget/LinearLayout;

    if-eqz v5, :cond_0

    .line 112
    sget v0, Lkr/pe/eung/livecam/R$id;->previewCard:I

    .line 113
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v6, v1

    check-cast v6, Lcom/google/android/material/card/MaterialCardView;

    if-eqz v6, :cond_0

    .line 118
    sget v0, Lkr/pe/eung/livecam/R$id;->previewView:I

    .line 119
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v7, v1

    check-cast v7, Landroidx/camera/view/PreviewView;

    if-eqz v7, :cond_0

    .line 124
    sget v0, Lkr/pe/eung/livecam/R$id;->statusOverlay:I

    .line 125
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v8, v1

    check-cast v8, Landroid/widget/LinearLayout;

    if-eqz v8, :cond_0

    .line 130
    sget v0, Lkr/pe/eung/livecam/R$id;->tvHint:I

    .line 131
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v9, v1

    check-cast v9, Landroid/widget/TextView;

    if-eqz v9, :cond_0

    .line 136
    sget v0, Lkr/pe/eung/livecam/R$id;->tvLogo:I

    .line 137
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v10, v1

    check-cast v10, Landroid/widget/TextView;

    if-eqz v10, :cond_0

    .line 142
    sget v0, Lkr/pe/eung/livecam/R$id;->tvStatus:I

    .line 143
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v11, v1

    check-cast v11, Landroid/widget/TextView;

    if-eqz v11, :cond_0

    .line 148
    sget v0, Lkr/pe/eung/livecam/R$id;->tvUrl:I

    .line 149
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v12, v1

    check-cast v12, Landroid/widget/TextView;

    if-eqz v12, :cond_0

    .line 154
    sget v0, Lkr/pe/eung/livecam/R$id;->tvViewers:I

    .line 155
    invoke-static {p0, v0}, Landroidx/viewbinding/ViewBindings;->findChildViewById(Landroid/view/View;I)Landroid/view/View;

    move-result-object v1

    move-object v13, v1

    check-cast v13, Landroid/widget/TextView;

    if-eqz v13, :cond_0

    .line 160
    new-instance v0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;

    move-object v3, p0

    check-cast v3, Landroidx/constraintlayout/widget/ConstraintLayout;

    move-object v2, v0

    invoke-direct/range {v2 .. v13}, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;-><init>(Landroidx/constraintlayout/widget/ConstraintLayout;Landroid/widget/LinearLayout;Landroid/widget/LinearLayout;Lcom/google/android/material/card/MaterialCardView;Landroidx/camera/view/PreviewView;Landroid/widget/LinearLayout;Landroid/widget/TextView;Landroid/widget/TextView;Landroid/widget/TextView;Landroid/widget/TextView;Landroid/widget/TextView;)V

    return-object v0

    .line 163
    :cond_0
    invoke-virtual {p0}, Landroid/view/View;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0, v0}, Landroid/content/res/Resources;->getResourceName(I)Ljava/lang/String;

    move-result-object p0

    .line 164
    new-instance v0, Ljava/lang/NullPointerException;

    const-string v1, "Missing required view with ID: "

    invoke-virtual {v1, p0}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/lang/NullPointerException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static inflate(Landroid/view/LayoutInflater;)Lkr/pe/eung/livecam/databinding/ActivityMainBinding;
    .locals 2

    const/4 v0, 0x0

    const/4 v1, 0x0

    .line 81
    invoke-static {p0, v0, v1}, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->inflate(Landroid/view/LayoutInflater;Landroid/view/ViewGroup;Z)Lkr/pe/eung/livecam/databinding/ActivityMainBinding;

    move-result-object p0

    return-object p0
.end method

.method public static inflate(Landroid/view/LayoutInflater;Landroid/view/ViewGroup;Z)Lkr/pe/eung/livecam/databinding/ActivityMainBinding;
    .locals 2

    .line 87
    sget v0, Lkr/pe/eung/livecam/R$layout;->activity_main:I

    const/4 v1, 0x0

    invoke-virtual {p0, v0, p1, v1}, Landroid/view/LayoutInflater;->inflate(ILandroid/view/ViewGroup;Z)Landroid/view/View;

    move-result-object p0

    if-eqz p2, :cond_0

    .line 89
    invoke-virtual {p1, p0}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    .line 91
    :cond_0
    invoke-static {p0}, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->bind(Landroid/view/View;)Lkr/pe/eung/livecam/databinding/ActivityMainBinding;

    move-result-object p0

    return-object p0
.end method


# virtual methods
.method public bridge synthetic getRoot()Landroid/view/View;
    .locals 1

    .line 21
    invoke-virtual {p0}, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->getRoot()Landroidx/constraintlayout/widget/ConstraintLayout;

    move-result-object v0

    return-object v0
.end method

.method public getRoot()Landroidx/constraintlayout/widget/ConstraintLayout;
    .locals 1

    .line 76
    iget-object v0, p0, Lkr/pe/eung/livecam/databinding/ActivityMainBinding;->rootView:Landroidx/constraintlayout/widget/ConstraintLayout;

    return-object v0
.end method
