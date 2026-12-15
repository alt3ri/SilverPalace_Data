local lt_Controller_SuspensionPrompt_Item = {}
local DisplayDirection = {
  None = 0,
  Up = 1,
  Down = 2,
  Left = 3,
  Right = 4,
  UL = 5,
  UR = 6,
  DL = 7,
  DR = 8
}
local EPS = 0.01
local DisplayInterval = 0.1
local MaxLayoutRetryCount = 5
local SideCornerNames = {
  "SizeBox_UL",
  "SizeBox_UR",
  "SizeBox_DL",
  "SizeBox_DR"
}
local TriangleNames = {
  [DisplayDirection.Up] = "SizeBox_Triangle_U",
  [DisplayDirection.Down] = "SizeBox_Triangle_D",
  [DisplayDirection.Left] = "SizeBox_Triangle_L",
  [DisplayDirection.Right] = "SizeBox_Triangle_R"
}
local SideCornerTriangleNames = {
  [DisplayDirection.UL] = "WidgetSwitcher_UL",
  [DisplayDirection.UR] = "WidgetSwitcher_UR",
  [DisplayDirection.DL] = "WidgetSwitcher_DL",
  [DisplayDirection.DR] = "WidgetSwitcher_DR"
}

function lt_Controller_SuspensionPrompt_Item:OnConstruct(ParentController)
  self.ParentController = ParentController
  self.BaseViewModel = self.ParentController.ViewModel
  self.Timer = _SP.DeclarationUtil.LuaTimerEvent()
  self.IconLoader = _SP.UIManager:CreateIconLoader("Controller_SuspensionPrompt")
  self.Timer:Bind(self, self.DelayedInterfaceUpdate)
  self:ResetData()
end

function lt_Controller_SuspensionPrompt_Item:Destruct()
  self:UnBindOnCoreTick()
  self.Timer:UnBind()
  self:ClearItemCloseOutBind()
  self.PendingCloseCallback = nil
  self.bClosingItem = false
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function lt_Controller_SuspensionPrompt_Item:SetSelfWidgetItem(InItemWidget)
  self.WidgetBP = InItemWidget
  if not self.WidgetBP then
    _SP.Logger.LogError("lt_Controller_SuspensionPrompt_Item:SetSelfWidgetItem \232\174\190\231\189\174\229\175\185\232\177\161\228\184\186\231\169\186")
    return
  end
  self:ResetData()
end

function lt_Controller_SuspensionPrompt_Item:SetCurrentDisplayComponent(InTarget, InConfigData, BorderStyleData, ...)
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    self:SetSelfWidgetItem(self.ParentController:TryGetItemWidget())
    if not self.WidgetBP or not self.WidgetBP:IsValid() then
      return nil
    end
  end
  self:ResetData()
  self.Timer:Reset()
  self.Target = InTarget
  self.ConfigData = InConfigData
  self.BorderStyleData = BorderStyleData
  self:LoadBorderStyle(self.BorderStyleData)
  local ItemController = self:SwitchCurrentDisplayComponent(self.ConfigData, ...)
  if nil == ItemController then
    return nil
  end
  if self.ConfigData and self.ConfigData.DisplayModeType then
    self:SwitchDisplayMode(self.ConfigData.DisplayModeType)
  end
  return ItemController
end

function lt_Controller_SuspensionPrompt_Item:CloseNowItem(OnFullyRemovedCallback, bImmediate)
  if self.bClosingItem then
    self.PendingCloseCallback = OnFullyRemovedCallback
    return
  end
  self:UnBindOnCoreTick()
  self.PendingCloseCallback = OnFullyRemovedCallback
  local ItemController = self.ItemController
  if not (self.ViewModel and ItemController) or not self.ConfigData then
    self:FinishCloseNowItem()
    return
  end
  if bImmediate or self:IsItemOpening() then
    self:CloseItemImmediately(ItemController)
    return
  end
  if not ItemController.bIsShow then
    self.ViewModel:CloseWidget(self.ConfigData.UMGItemName)
    self:FinishCloseNowItem()
    return
  end
  self.bClosingItem = true
  self:ClearItemCloseOutBind()
  self.ItemCloseOutBindID = ItemController:RegisterCommonOutAnimationEndDelegate(self, self.OnItemCommonOutAnimationEnd)
  self.ViewModel:CloseWidget(self.ConfigData.UMGItemName)
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:StopAllAnimations()
    self.WidgetBP:PlayAnimation("Common_Out")
  else
    self:FinishCloseNowItem()
  end
end

function lt_Controller_SuspensionPrompt_Item:IsItemOpening()
  local ItemController = self.ItemController
  if not ItemController then
    return false
  end
  if ItemController.CurrentInAnimationPlayState == "Common_In" then
    return true
  end
  return self:IsWidgetAnimationPlaying(self.WidgetBP, "Common_In")
end

function lt_Controller_SuspensionPrompt_Item:IsWidgetAnimationPlaying(Widget, AnimationName)
  if not Widget or not Widget:IsValid() then
    return false
  end
  local bOK, bPlaying = pcall(function()
    local Animation = Widget[AnimationName]
    if not Animation then
      return false
    end
    return Widget:IsAnimationPlaying(Animation)
  end)
  return bOK and true == bPlaying
end

function lt_Controller_SuspensionPrompt_Item:CloseItemImmediately(ItemController)
  ItemController = ItemController or self.ItemController
  if ItemController then
    local bNeedPlayCommonOut = ItemController.bNeedPlayCommonOutAnimation
    ItemController.bNeedPlayCommonOutAnimation = false
    if self.ViewModel and self.ConfigData then
      self.ViewModel:CloseWidget(self.ConfigData.UMGItemName)
    end
    ItemController.bNeedPlayCommonOutAnimation = bNeedPlayCommonOut
  end
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:StopAllAnimations()
  end
  self:FinishCloseNowItem()
end

function lt_Controller_SuspensionPrompt_Item:ClearItemCloseOutBind()
  local ItemController = self.ItemController
  if ItemController and self.ItemCloseOutBindID then
    ItemController:UnRegisterCommonOutAnimationEndDelegate(self.ItemCloseOutBindID)
  end
  self.ItemCloseOutBindID = nil
end

function lt_Controller_SuspensionPrompt_Item:OnItemCommonOutAnimationEnd(ItemController)
  if ItemController and self.ItemCloseOutBindID then
    ItemController:UnRegisterCommonOutAnimationEndDelegate(self.ItemCloseOutBindID)
  end
  self.ItemCloseOutBindID = nil
  self:FinishCloseNowItem()
end

function lt_Controller_SuspensionPrompt_Item:FinishCloseNowItem()
  self.bClosingItem = false
  self:ClearItemCloseOutBind()
  local ItemController = self.ItemController
  if self.WidgetBP and ItemController and ItemController.WidgetBP then
    _SP.UIUtil.RemoveChildFromPanel(self.WidgetBP.SizeBox_Main, ItemController.WidgetBP, ItemController.ControllerID)
  end
  self.ItemController = nil
  local Callback = self.PendingCloseCallback
  self.PendingCloseCallback = nil
  if Callback then
    Callback()
  end
end

function lt_Controller_SuspensionPrompt_Item:GetItemController()
  return self.ItemController
end

function lt_Controller_SuspensionPrompt_Item:LoadBorderStyle(InBorderStyle)
  self.BorderSize = 0
  self.ArrowSize = {0, 0}
  self.ArrowOffset = 0
  self.IsArrowLonger = false
  self.BorderPadding = UE.FMargin()
  if InBorderStyle then
    self.BorderSize = InBorderStyle.BorderSize or 0
    if InBorderStyle.ArrowSize then
      self.ArrowSize = InBorderStyle.ArrowSize
      self.ArrowOffset = math.abs(self.BorderSize - self.ArrowSize[1])
      self.IsArrowLonger = self.BorderSize < self.ArrowSize[1]
    end
    if InBorderStyle.BorderPadding then
      self.BorderPadding.Left = InBorderStyle.BorderPadding[1]
      self.BorderPadding.Top = InBorderStyle.BorderPadding[2]
      self.BorderPadding.Right = InBorderStyle.BorderPadding[3]
      self.BorderPadding.Bottom = InBorderStyle.BorderPadding[4]
    end
    if InBorderStyle.ArrowPath then
      self.IconLoader:LoadIcon(InBorderStyle.ArrowPath, self, self.LoadImgEndCallback, "ArrowPath")
    end
    if InBorderStyle.ArrowPath_UL then
      self.IconLoader:LoadIcon(InBorderStyle.ArrowPath_UL, self, self.LoadImgEndCallback, "ArrowPath", "UL")
    end
    if InBorderStyle.ArrowPath_UR then
      self.IconLoader:LoadIcon(InBorderStyle.ArrowPath_UR, self, self.LoadImgEndCallback, "ArrowPath", "UR")
    end
    if InBorderStyle.ArrowPath_DL then
      self.IconLoader:LoadIcon(InBorderStyle.ArrowPath_DL, self, self.LoadImgEndCallback, "ArrowPath", "DL")
    end
    if InBorderStyle.ArrowPath_DR then
      self.IconLoader:LoadIcon(InBorderStyle.ArrowPath_DR, self, self.LoadImgEndCallback, "ArrowPath", "DR")
    end
    if InBorderStyle.BorderPath_UL then
      self.IconLoader:LoadIcon(InBorderStyle.BorderPath_UL, self, self.LoadImgEndCallback, "BorderPath", "UL")
    end
    if InBorderStyle.BorderPath_UR then
      self.IconLoader:LoadIcon(InBorderStyle.BorderPath_UR, self, self.LoadImgEndCallback, "BorderPath", "UR")
    end
    if InBorderStyle.BorderPath_DL then
      self.IconLoader:LoadIcon(InBorderStyle.BorderPath_DL, self, self.LoadImgEndCallback, "BorderPath", "DL")
    end
    if InBorderStyle.BorderPath_DR then
      self.IconLoader:LoadIcon(InBorderStyle.BorderPath_DR, self, self.LoadImgEndCallback, "BorderPath", "DR")
    end
  end
  for _, Name in pairs(TriangleNames) do
    local Widget = self.WidgetBP[Name]
    if Widget then
      Widget:SetWidthOverride(self.ArrowSize[1])
      Widget:SetHeightOverride(self.ArrowSize[2])
    end
  end
end

function lt_Controller_SuspensionPrompt_Item:LoadImgEndCallback(Img, Key, Direction)
  local WidgetName = ""
  if "ArrowPath" == Key then
    if not Direction then
      if self.WidgetBP.Image_Triangle_U then
        self.WidgetBP.Image_Triangle_U:SetBrushFromTexture(Img)
      end
      if self.WidgetBP.Image_Triangle_D then
        self.WidgetBP.Image_Triangle_D:SetBrushFromTexture(Img)
      end
      if self.WidgetBP.Image_Triangle_L then
        self.WidgetBP.Image_Triangle_L:SetBrushFromTexture(Img)
      end
      if self.WidgetBP.Image_Triangle_R then
        self.WidgetBP.Image_Triangle_R:SetBrushFromTexture(Img)
      end
      return
    else
      WidgetName = "Image_Emphasize_" .. Direction
    end
  elseif "BorderPath" == Key then
    WidgetName = "Image_Border_" .. Direction
  end
  local Widget = self.WidgetBP[WidgetName]
  if Widget then
    Widget:SetBrushFromTexture(Img)
  end
end

function lt_Controller_SuspensionPrompt_Item:BindOnCoreTick()
  if not self.TickHandle then
    self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function lt_Controller_SuspensionPrompt_Item:UnBindOnCoreTick()
  if self.TickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
    self.TickHandle = nil
  end
end

function lt_Controller_SuspensionPrompt_Item:OnCoreTick(DeltaSeconds)
  self.Timer:TickEvent(DeltaSeconds)
  if self.PendingLayoutRetry then
    self.PendingLayoutRetry = false
    self.Timer:Start(false, DisplayInterval)
  end
end

function lt_Controller_SuspensionPrompt_Item:ResetData()
  self.NowDisplayDirection = DisplayDirection.None
  self.DisplayMode = _SP.DataManager.DataEnumTypeConfig.DisplayModeType.OnlyBorder
  self.BaseStartPos = nil
  self.BaseEndPos = nil
  self.PendingLayoutRetry = false
  self:HideAllBorders()
end

function lt_Controller_SuspensionPrompt_Item:HideAllBorders()
  if self.WidgetBP then
    for key, value in pairs(TriangleNames) do
      local Widget = self.WidgetBP[value]
      if Widget then
        Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    for key, value in pairs(SideCornerNames) do
      local Widget = self.WidgetBP[value]
      if Widget then
        Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    for key, value in pairs(DisplayDirection) do
      self:DisplaySpecifiedDirectionalMarkers(value, false)
    end
  end
end

function lt_Controller_SuspensionPrompt_Item:NeedShowDisplayBorder(IsShow)
  for key, value in pairs(SideCornerNames) do
    local Widget = self.WidgetBP[value]
    if Widget then
      Widget:SetVisibility(IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function lt_Controller_SuspensionPrompt_Item:DisplaySpecifiedDirectionalMarkers(InDirection, IsShow)
  if InDirection == DisplayDirection.None then
    return
  end
  if InDirection >= DisplayDirection.UL then
    local Widget = self.WidgetBP[SideCornerTriangleNames[InDirection]]
    if Widget then
      Widget:SetActiveWidgetIndex(IsShow and 1 or 0)
    end
  else
    local Widget = self.WidgetBP[TriangleNames[InDirection]]
    if Widget then
      Widget:SetVisibility(IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function lt_Controller_SuspensionPrompt_Item:DisplayCurrentContent(IsShow)
  local ItemController = self.ItemController
  local ItemWidget = ItemController and ItemController.WidgetBP
  if not ItemWidget or not ItemWidget:IsValid() then
    return
  end
  if IsShow then
    ItemWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if ItemWidget.Common_In then
      if self.WidgetBP and self.WidgetBP:IsValid() then
        self.WidgetBP:StopAllAnimations()
        self.WidgetBP:PlayAnimation("Common_In")
      end
      ItemWidget:StopAllAnimations()
      ItemWidget:PlayAnimation("Common_In")
    end
    if ItemController.InterfaceDisplay and type(ItemController.InterfaceDisplay) == "function" then
      ItemController:InterfaceDisplay()
    end
  else
    ItemWidget:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function lt_Controller_SuspensionPrompt_Item:SwitchCurrentDisplayComponent(InConfigData, ...)
  self.ItemController = nil
  self.ViewModel = self.BaseViewModel
  if InConfigData.UMGItemName and InConfigData.UMGItemName ~= "" and InConfigData.SubModuleName and "" ~= InConfigData.SubModuleName and InConfigData.SubModuleName ~= "GlobalFloatingPrompt" then
    local SubModule = self.ParentController:GetOtherSubModule(InConfigData.SubModuleName)
    if SubModule then
      self.ViewModel = SubModule:GetViewModel()
    end
  end
  self.ItemController = self.ViewModel:GetWidgetLuaObject(InConfigData.UMGItemName)
  if self.ItemController == nil then
    _SP.Logger.LogError("c_UMG_GFP_SuspensionPrompt:SetNewItemUseName \232\175\183\230\163\128\230\159\165 " .. tostring(InConfigData.UMGItemName) .. " \233\133\141\231\189\174\230\152\175\229\144\166\230\173\163\231\161\174")
    return nil
  end
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.SizeBox_Main, self.ParentController.WidgetBP, self.ParentController.ControllerID, self.ItemController.WidgetBP, self.ItemController.ControllerID)
  self.ViewModel:OpenWidget(InConfigData.UMGItemName)
  self:DisplayCurrentContent(false)
  if self.ItemController and type(self.ItemController.SetShowData) == "function" then
    self.ItemController:SetShowData(...)
  end
  return self.ItemController
end

function lt_Controller_SuspensionPrompt_Item:SwitchDisplayMode(InNewDisplayMode)
  self:HideAllBorders()
  for key, Name in pairs(SideCornerNames) do
    local Widget = self.WidgetBP[Name]
    if Widget then
      Widget:SetWidthOverride(0)
      Widget:SetHeightOverride(0)
      local OverlaySlot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(Widget)
      if OverlaySlot then
        OverlaySlot:SetPadding(UE.FMargin())
      end
    end
  end
  self.BaseMargin = UE.FMargin()
  self.DisplayMode = InNewDisplayMode
  local OverlaySlot_Main = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(self.WidgetBP.SizeBox_Main)
  if self.DisplayMode == _SP.DataManager.DataEnumTypeConfig.DisplayModeType.None then
    self:NeedShowDisplayBorder(false)
    if OverlaySlot_Main then
      OverlaySlot_Main:SetPadding(self.BaseMargin)
    end
    self:SetInitialMargin()
    self:DisplayCurrentContent(true)
  else
    self:NeedShowDisplayBorder(true)
    self.BaseMargin.Left = self.BorderSize + self.BorderPadding.Left
    self.BaseMargin.Right = self.BorderSize + self.BorderPadding.Right
    self.BaseMargin.Top = self.BorderSize + self.BorderPadding.Top
    self.BaseMargin.Bottom = self.BorderSize + self.BorderPadding.Bottom
    if OverlaySlot_Main then
      OverlaySlot_Main:SetPadding(self.BaseMargin)
    end
    self:SetInitialMargin()
    self.LayoutRetryCount = 0
    self.PendingLayoutRetry = false
    self:BindOnCoreTick()
    self.Timer:Start(false, DisplayInterval)
  end
end

function lt_Controller_SuspensionPrompt_Item:DelayedInterfaceUpdate()
  if not self:CanUpdateLayout() then
    self:RetryLayoutUpdate()
    return
  end
  local BaseRet, BaseStartPos, BaseEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(self.WidgetBP.SizeBox_Main)
  if not BaseRet then
    self:RetryLayoutUpdate()
    return
  end
  if self.BaseStartPos == BaseStartPos and self.BaseEndPos == BaseEndPos then
    self:UnBindOnCoreTick()
    return
  end
  self.BaseStartPos = BaseStartPos
  self.BaseEndPos = BaseEndPos
  local SizeList, BaseSize = self:CalculateLayoutSizeList(BaseStartPos, BaseEndPos)
  if self:NeedsDirectionalMarkers() then
    self:UpdateDirectionAndArrow(BaseStartPos, BaseEndPos, SizeList, BaseSize)
  end
  local Margin = self:TryGetMarginByDirection(self.NowDisplayDirection)
  self:ApplyBorderSizes(SizeList)
  self:ApplyMarginToSlots(Margin)
  self:DisplayCurrentContent(true)
  self:UnBindOnCoreTick()
end

function lt_Controller_SuspensionPrompt_Item:RetryLayoutUpdate()
  self.LayoutRetryCount = (self.LayoutRetryCount or 0) + 1
  if self.LayoutRetryCount > MaxLayoutRetryCount then
    self.PendingLayoutRetry = false
    self:UnBindOnCoreTick()
    _SP.Logger.LogWarn("lt_Controller_SuspensionPrompt_Item:DelayedInterfaceUpdate \229\184\131\229\177\128\233\135\141\232\175\149\232\182\133\233\153\144\239\188\140\230\156\172\230\172\161\232\190\185\230\161\134\232\174\161\231\174\151\230\148\190\229\188\131")
    return
  end
  self.PendingLayoutRetry = true
end

function lt_Controller_SuspensionPrompt_Item:CanUpdateLayout()
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    local DisplayMode = self.DisplayMode
    self:SetSelfWidgetItem(self.ParentController:TryGetItemWidget())
    self.DisplayMode = DisplayMode
    if not self.WidgetBP or not self.WidgetBP:IsValid() then
      return false
    end
  end
  if not self.Target or not self.Target:IsValid() then
    return false
  end
  if self.DisplayMode == _SP.DataManager.DataEnumTypeConfig.DisplayModeType.None then
    return false
  end
  return true
end

function lt_Controller_SuspensionPrompt_Item:CalculateLayoutSizeList(BaseStartPos, BaseEndPos)
  local BaseSize = UE.UKismetMathLibrary.GetAbs2D(BaseStartPos - BaseEndPos)
  BaseSize.X = BaseSize.X + self.BorderSize * 2
  BaseSize.Y = BaseSize.Y + self.BorderSize * 2
  local SizeList = {}
  SizeList[1] = {
    math.floor(BaseSize.X / 2),
    math.floor(BaseSize.Y / 2)
  }
  SizeList[2] = {
    BaseSize.X - SizeList[1][1],
    math.floor(BaseSize.Y / 2)
  }
  SizeList[3] = {
    math.floor(BaseSize.X / 2),
    BaseSize.Y - SizeList[1][2]
  }
  SizeList[4] = {
    BaseSize.X - SizeList[1][1],
    BaseSize.Y - SizeList[2][2]
  }
  return SizeList, BaseSize
end

function lt_Controller_SuspensionPrompt_Item:NeedsDirectionalMarkers()
  local Mode = self.DisplayMode
  return Mode == _SP.DataManager.DataEnumTypeConfig.DisplayModeType.BordersAndPointing or Mode == _SP.DataManager.DataEnumTypeConfig.DisplayModeType.OnlyPointing
end

function lt_Controller_SuspensionPrompt_Item:UpdateDirectionAndArrow(BaseStartPos, BaseEndPos, SizeList, BaseSize)
  local TargetRet, TargetStartPos, TargetEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(self.Target)
  if not TargetRet then
    return
  end
  local Padding
  self.NowDisplayDirection, Padding = self:CalculateDisplayDirectionByRect(BaseStartPos, BaseEndPos, TargetStartPos, TargetEndPos, self.ArrowSize[1])
  if self.NowDisplayDirection ~= DisplayDirection.None and self.NowDisplayDirection <= DisplayDirection.Right then
    local Margin = self:TryGetMarginByDirection(self.NowDisplayDirection)
    self:PlaceArrowWidget(SizeList, BaseSize, Padding, Margin)
  end
  self:DisplaySpecifiedDirectionalMarkers(self.NowDisplayDirection, true)
end

function lt_Controller_SuspensionPrompt_Item:PlaceArrowWidget(SizeList, BaseSize, Padding, Margin)
  local Direction = self.NowDisplayDirection
  local Widget = self.WidgetBP[TriangleNames[Direction]]
  if not Widget then
    return
  end
  local ArrowPadding = self:BuildArrowPadding(Padding, Margin, Direction)
  local OverlaySlot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(Widget)
  if OverlaySlot then
    OverlaySlot:SetPadding(ArrowPadding)
  end
  self:ResizeBorderForArrow(SizeList, BaseSize, Padding, Direction)
end

function lt_Controller_SuspensionPrompt_Item:BuildArrowPadding(Padding, Margin, Direction)
  local ArrowPadding = UE.FMargin()
  ArrowPadding.Left = Padding.Left
  ArrowPadding.Top = Padding.Top
  ArrowPadding.Right = Padding.Right
  ArrowPadding.Bottom = Padding.Bottom
  if Direction == DisplayDirection.Up or Direction == DisplayDirection.Down then
    local shiftX = (Margin.Left - Margin.Right) * 0.5
    ArrowPadding.Left = Padding.Left - shiftX
  elseif Direction == DisplayDirection.Left or Direction == DisplayDirection.Right then
    local shiftY = (Margin.Top - Margin.Bottom) * 0.5
    ArrowPadding.Top = Padding.Top - shiftY
  end
  return ArrowPadding
end

function lt_Controller_SuspensionPrompt_Item:ResizeBorderForArrow(SizeList, BaseSize, Padding, Direction)
  if Direction == DisplayDirection.Up or Direction == DisplayDirection.Down then
    local LeftWidth = Padding.Left
    SizeList[Direction * 2 - 1][1] = LeftWidth
    SizeList[Direction * 2][1] = BaseSize.X - LeftWidth - self.ArrowSize[1]
  else
    local ArrowGap = self.ArrowSize[2] or self.ArrowSize[1]
    local TopHeight = Padding.Top
    if Direction == DisplayDirection.Left then
      SizeList[1][2] = TopHeight
      SizeList[3][2] = BaseSize.Y - TopHeight - ArrowGap
    elseif Direction == DisplayDirection.Right then
      SizeList[2][2] = TopHeight
      SizeList[4][2] = BaseSize.Y - TopHeight - ArrowGap
    end
  end
end

function lt_Controller_SuspensionPrompt_Item:ApplyBorderSizes(SizeList)
  local DisplayModeType = _SP.DataManager.DataEnumTypeConfig.DisplayModeType
  if self.DisplayMode == DisplayModeType.BordersAndPointing or self.DisplayMode == DisplayModeType.OnlyBorder then
    for key, Name in pairs(SideCornerNames) do
      local Widget = self.WidgetBP[Name]
      if Widget and SizeList[key] then
        Widget:SetWidthOverride(SizeList[key][1])
        Widget:SetHeightOverride(SizeList[key][2])
      end
    end
    self:NeedShowDisplayBorder(true)
  elseif self.DisplayMode == DisplayModeType.OnlyPointing then
    self:NeedShowDisplayBorder(false)
  end
end

function lt_Controller_SuspensionPrompt_Item:SetInitialMargin()
  self.InitialMargin = UE.FMargin()
  self.InitialMargin.Left = self.BaseMargin.Left
  self.InitialMargin.Top = self.BaseMargin.Top
  self.InitialMargin.Right = self.BaseMargin.Right
  self.InitialMargin.Bottom = self.BaseMargin.Bottom
end

function lt_Controller_SuspensionPrompt_Item:ApplyMarginToSlots(Margin)
  for key, Name in pairs(SideCornerNames) do
    local Widget = self.WidgetBP[Name]
    if Widget then
      local OverlaySlot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(Widget)
      if OverlaySlot then
        OverlaySlot:SetPadding(Margin)
      end
    end
  end
  local OverlaySlot_Main = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(self.WidgetBP.SizeBox_Main)
  if OverlaySlot_Main then
    local InitialMargin = self.InitialMargin or UE.FMargin()
    self.BaseMargin.Top = InitialMargin.Top + Margin.Top
    self.BaseMargin.Bottom = InitialMargin.Bottom + Margin.Bottom
    self.BaseMargin.Left = InitialMargin.Left + Margin.Left
    self.BaseMargin.Right = InitialMargin.Right + Margin.Right
    OverlaySlot_Main:SetPadding(self.BaseMargin)
  end
end

function lt_Controller_SuspensionPrompt_Item:TryGetMarginByDirection(InDirection)
  local OutMargin = UE.FMargin()
  local bOnlyPointing = self.DisplayMode == _SP.DataManager.DataEnumTypeConfig.DisplayModeType.OnlyPointing
  if InDirection <= DisplayDirection.Down then
    if self.IsArrowLonger then
      if InDirection == DisplayDirection.Up then
        OutMargin.Top = self.ArrowOffset
      elseif InDirection == DisplayDirection.Down then
        OutMargin.Bottom = self.ArrowOffset
      end
    end
    if bOnlyPointing then
      OutMargin.Left = self.BorderSize * -1
    end
  elseif InDirection <= DisplayDirection.Right then
    if self.IsArrowLonger then
      if InDirection == DisplayDirection.Left then
        OutMargin.Left = self.ArrowOffset
      elseif InDirection == DisplayDirection.Right then
        OutMargin.Right = self.ArrowOffset
      end
    end
    if bOnlyPointing then
      OutMargin.Top = self.BorderSize * -1
    end
  end
  return OutMargin
end

function lt_Controller_SuspensionPrompt_Item:CalculateDisplayDirectionByRect(BaseStartPos, BaseEndPos, TargetStartPos, TargetEndPos, OverlapThreshold)
  local Margin = UE.FMargin()
  local baseMinX = math.min(BaseStartPos.X, BaseEndPos.X)
  local baseMaxX = math.max(BaseStartPos.X, BaseEndPos.X)
  local baseMinY = math.min(BaseStartPos.Y, BaseEndPos.Y)
  local baseMaxY = math.max(BaseStartPos.Y, BaseEndPos.Y)
  local tgtMinX = math.min(TargetStartPos.X, TargetEndPos.X)
  local tgtMaxX = math.max(TargetStartPos.X, TargetEndPos.X)
  local tgtMinY = math.min(TargetStartPos.Y, TargetEndPos.Y)
  local tgtMaxY = math.max(TargetStartPos.Y, TargetEndPos.Y)
  local overlapMinX = math.max(baseMinX, tgtMinX)
  local overlapMaxX = math.min(baseMaxX, tgtMaxX)
  local overlapMinY = math.max(baseMinY, tgtMinY)
  local overlapMaxY = math.min(baseMaxY, tgtMaxY)
  local overlapX = overlapMaxX - overlapMinX
  local overlapY = overlapMaxY - overlapMinY
  local baseInsideTarget = baseMinX >= tgtMinX - EPS and baseMaxX <= tgtMaxX + EPS and baseMinY >= tgtMinY - EPS and baseMaxY <= tgtMaxY + EPS
  local targetInsideBase = tgtMinX >= baseMinX - EPS and tgtMaxX <= baseMaxX + EPS and tgtMinY >= baseMinY - EPS and tgtMaxY <= baseMaxY + EPS
  if baseInsideTarget or targetInsideBase then
    return DisplayDirection.None, Margin
  end
  local baseCX = (baseMinX + baseMaxX) * 0.5
  local baseCY = (baseMinY + baseMaxY) * 0.5
  local tgtCX = (tgtMinX + tgtMaxX) * 0.5
  local tgtCY = (tgtMinY + tgtMaxY) * 0.5
  local baseWidth = baseMaxX - baseMinX
  local baseHeight = baseMaxY - baseMinY
  if OverlapThreshold <= overlapX then
    local ArrowWidth = self.ArrowSize[1] or 0
    local localOverlapX = (overlapMinX + overlapMaxX - OverlapThreshold) * 0.5 - baseMinX
    Margin.Left = self.clamp(localOverlapX, self.BorderSize, math.max(self.BorderSize, baseWidth - ArrowWidth))
    local Direction = baseCY > tgtCY and DisplayDirection.Up or DisplayDirection.Down
    return Direction, Margin
  end
  if OverlapThreshold <= overlapY then
    local ArrowHeight = self.ArrowSize[2] or self.ArrowSize[1] or 0
    local localOverlapY = (overlapMinY + overlapMaxY - OverlapThreshold) * 0.5 - baseMinY
    Margin.Top = self.clamp(localOverlapY, self.BorderSize, math.max(self.BorderSize, baseHeight - ArrowHeight))
    local Direction = baseCX > tgtCX and DisplayDirection.Left or DisplayDirection.Right
    return Direction, Margin
  end
  if baseCY > tgtCY then
    return baseCX > tgtCX and DisplayDirection.UL or DisplayDirection.UR, Margin
  else
    return baseCX > tgtCX and DisplayDirection.DL or DisplayDirection.DR, Margin
  end
end

function lt_Controller_SuspensionPrompt_Item.clamp(value, min, max)
  return math.min(math.max(value, min), max)
end

return lt_Controller_SuspensionPrompt_Item
