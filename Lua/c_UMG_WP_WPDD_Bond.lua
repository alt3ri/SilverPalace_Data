local c_UMG_WP_WPDD_Bond = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPDD_Bond:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LinearColor_Entry = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    StaticText_NextStage = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_Tip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_NextBondStage = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BondType = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_NextArrow = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_QualityBG = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_BondAffix = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_CurDesc = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Vis_NextBondStage = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_NextArrow = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Vis_QualityBG = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Vis_BondAffix = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_CurDesc = UE.ESlateVisibility.SelfHitTestInvisible
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("StaticText_NextStage", 1910000050)
  self.OnEntryInitializedHandle_Cur = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Cur.BP_OnEntryInitialized, self, self.OnEntryInitialized_Cur)
  self.OnEntryInitializedHandle_Next = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Next.BP_OnEntryInitialized, self, self.OnEntryInitialized_Next)
  self.OnEntryInitializedHandle_Lv = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Entry.List_Lv.BP_OnEntryInitialized, self, self.OnEntryInitialized_Lv)
  self.OnEntryInitializedHandle_Affix = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Affix.BP_OnEntryInitialized, self, self.OnEntryInitialized_Affix)
end

function c_UMG_WP_WPDD_Bond:OnUnInitialize()
  if self.BondImage_LoadHandle then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.BondImage_LoadHandle)
    self.BondImage_LoadHandle = nil
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle_Cur)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle_Next)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle_Lv)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle_Affix)
end

function c_UMG_WP_WPDD_Bond:OnShow()
  self:OnInitNavigation()
end

function c_UMG_WP_WPDD_Bond:OnHidden()
  self:OnUnInitNavigation()
end

function c_UMG_WP_WPDD_Bond:Open(BondID, CurPoint)
  local NameID = -1
  local BondType = _SP.DataManager.DataEnumTypeConfig.BondType.Main
  self.CurStageDescList = {}
  self.NextStageDescList = {}
  self.BondStageList = {}
  self.AffixIDList = {}
  self.BondStage = 0
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("SwitcherIndex_Icon", 0)
  local BondUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessBondTable, BondID)
  if BondUIConfig then
    NameID = BondUIConfig.Name
  end
  local BondConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable, BondID)
  if BondConfig and BondConfig.Bond then
    self.BondStageList = BondConfig.Bond
    BondType = BondConfig.BondType or _SP.DataManager.DataEnumTypeConfig.BondType.Main
  end
  self.BondStage = self.ParentSubModule:GetBondStageByBondPoint(BondID, CurPoint)
  self.CurStageDescList = self.ParentSubModule:GetBondStageDescList(BondID, self.BondStage)
  self.NextStageDescList = self.ParentSubModule:GetBondStageDescList(BondID, self.BondStage + 1)
  self.BondImage_LoadHandle = _SP.UIManager.UIIconManager:SetImageByBondID(self.WidgetBP.UMG_Entry.img_icon, BondID)
  if BondType == _SP.DataManager.DataEnumTypeConfig.BondType.Main then
    self:SetWidgetLuaBindingLocalizedText("Text_BondType", 1910000109, _SP.LocalizeUtil.LocalizeMark(0), 1910000074)
  else
    self:SetWidgetLuaBindingLocalizedText("Text_BondType", 1910000109, _SP.LocalizeUtil.LocalizeMark(0), 1910000075)
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Name", NameID)
  local LinearColor = self.ParentSubModule:GetQualityColorByRewardName("Bond", self.BondStage)
  self:SetWidgetLuaBindingValue("LinearColor_Entry", LinearColor)
  local CurAffixList = self.ParentSubModule:GetBondStageAffixList(BondID, self.BondStage)
  local NextAffixList = self.ParentSubModule:GetBondStageAffixList(BondID, self.BondStage + 1)
  local TotalAffixList = {}
  for _, AffixID in pairs(CurAffixList) do
    TotalAffixList[AffixID] = 1
  end
  for _, AffixID in pairs(NextAffixList) do
    TotalAffixList[AffixID] = 1
  end
  for AffixID, v in pairs(TotalAffixList) do
    self.AffixIDList[#self.AffixIDList + 1] = AffixID
  end
  self:InitView()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_WP_WPDD_Bond:InitView()
  if #self.NextStageDescList > 0 then
    self:SetWidgetLuaBindingValue("Vis_NextBondStage", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Vis_NextBondStage", UE.ESlateVisibility.Collapsed)
  end
  if 0 == self.BondStage then
    self:SetWidgetLuaBindingValue("Vis_QualityBG", UE.ESlateVisibility.Hidden)
    self:SetWidgetLuaBindingValue("Vis_NextArrow", UE.ESlateVisibility.Hidden)
  else
    self:SetWidgetLuaBindingValue("Vis_QualityBG", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Vis_NextArrow", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.WidgetBP.UniFallView_Next:BP_ResetItems(#self.NextStageDescList)
  self.WidgetBP.UniFallView_Cur:BP_ResetItems(#self.CurStageDescList)
  self.WidgetBP.UMG_Entry.List_Lv:BP_ResetItems(#self.BondStageList)
  self.WidgetBP.UniFallView_Affix:BP_ResetItems(#self.AffixIDList)
  if 0 == #self.AffixIDList then
    self:SetWidgetLuaBindingValue("Vis_BondAffix", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Vis_BondAffix", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if 0 == #self.CurStageDescList then
    self:SetWidgetLuaBindingValue("Vis_CurDesc", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Vis_CurDesc", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_WPDD_Bond:OnEntryInitialized_Cur(DelegateID, Index, Widget)
  local DescText = self.CurStageDescList[Index + 1]
  Widget.SPRichTextBlock_Desc:SetText(DescText)
end

function c_UMG_WP_WPDD_Bond:OnEntryInitialized_Next(DelegateID, Index, Widget)
  local DescText = self.NextStageDescList[Index + 1]
  Widget.SPRichTextBlock_Desc:SetText(DescText)
end

function c_UMG_WP_WPDD_Bond:OnEntryInitialized_Lv(DelegateID, Index, Widget)
  local RichTextFlag
  if Index == self.BondStage - 1 then
    RichTextFlag = "<S_Title28>"
  end
  if RichTextFlag then
    Widget.RichText_Number:SetText(RichTextFlag .. self.BondStageList[Index + 1] .. "</>")
  else
    Widget.RichText_Number:SetText(self.BondStageList[Index + 1])
  end
  if Index + 1 == #self.BondStageList then
    Widget.Text_Separate:SetVisibility(UE.ESlateVisibility.Hidden)
  else
    Widget.Text_Separate:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_WPDD_Bond:OnEntryInitialized_Affix(DelegateID, Index, Widget)
  local AffixID = self.AffixIDList[Index + 1]
  local AffixUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Annotation, AffixID)
  if not AffixUIConfig then
    return
  end
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("TempText", 1910000109, _SP.LocalizeUtil.LocalizeMark(0), AffixUIConfig.Name)
  Widget.SPRichTextBlock_Type:SetText(self.ViewModel.TempText)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("TempText", AffixUIConfig.Desc)
  Widget.SPRichTextBlock_Desc:SetText(self.ViewModel.TempText)
end

function c_UMG_WP_WPDD_Bond:Btn_Close_OnButtonClicked()
  self.ParentSubModule:Exit()
end

function c_UMG_WP_WPDD_Bond:OnExitKeyExecute()
  self:Btn_Close_OnButtonClicked()
end

function c_UMG_WP_WPDD_Bond:OnInitNavigation()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_WP_WPDD_Bond:OnUnInitNavigation()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_WP_WPDD_Bond:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      _SP.UIUtil.ScrollBoxNavigationHappened(self.WidgetBP.SPScrollBox, UIInputEvent.AxisValue)
    end
    return true
  end
  return false
end

function c_UMG_WP_WPDD_Bond:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_WP_WPDD_Bond:OnOperationLoaded(Controller)
  self.OperationController = Controller
  if self.WidgetBP.Overlay_Operation then
    local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
    OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  end
  local OperationList_Gamepad = {
    {DescID = 1600000108}
  }
  Controller:SetOperationOnGamepad(OperationList_Gamepad)
end

function c_UMG_WP_WPDD_Bond:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_WP_WPDD_Bond:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self:SetWidgetLuaBindingLocalizedText("StaticText_Tip", 1910000166)
  else
    self:SetWidgetLuaBindingLocalizedText("StaticText_Tip", 1910000010)
  end
end

return c_UMG_WP_WPDD_Bond
