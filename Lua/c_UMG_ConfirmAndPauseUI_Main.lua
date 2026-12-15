local c_UMG_ConfirmAndPauseUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_Main:OnConstruct()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Info_SPRich_Info_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Close_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ConfirmAndPauseUI_Toast_Disabled_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ConfirmAndPauseUI_Toast_Disabled_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_ConfirmAndPauseUI_Main:OnInitialize()
  self.MainBtnBind = {}
  self.ButtomBtnBind = {}
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.MainViewInit_Handle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Main.BP_OnEntryInitialized, self, self.OnMainViewInitialized)
  self.MainViewReleased_Handle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Main.BP_OnEntryReleased, self, self.OnMainViewReleased)
  self.ButtomViewInit_Handle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.LIst_Buttom.BP_OnEntryInitialized, self, self.OnButtomViewInitialized)
  self.ButtomViewReleased_Handle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.LIst_Buttom.BP_OnEntryReleased, self, self.OnButtomViewReleased)
  self.RuleBtnClicked_Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Info.Btn_Info_Cilck.OnClicked, self, self.OnFeatureInfoClicked)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1000012158)
  self:SetWidgetLuaBindingValue("UMG_Close_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Close_WidgetSwitcher_Btn_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("UMG_Info_SPRich_Info_Number_Text", 1011400005)
  self.System = self:GetSubModuleSystem("ConfirmAndPauseUI")
end

function c_UMG_ConfirmAndPauseUI_Main:OnUnInitialize()
  if self.MainViewInit_Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainViewInit_Handle)
    self.MainViewInit_Handle = nil
  end
  if self.MainViewReleased_Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainViewReleased_Handle)
    self.MainViewReleased_Handle = nil
  end
  if self.RuleBtnClicked_Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RuleBtnClicked_Handle)
    self.RuleBtnClicked_Handle = nil
  end
  for k, v in pairs(self.MainBtnBind) do
    self:ClearMainBind(k)
  end
  if self.ButtomViewInit_Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtomViewInit_Handle)
    self.ButtomViewInit_Handle = nil
  end
  if self.ButtomViewReleased_Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtomViewReleased_Handle)
    self.ButtomViewReleased_Handle = nil
  end
  for k, v in pairs(self.ButtomBtnBind) do
    self:ClearButtomBind(k)
  end
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_ConfirmAndPauseUI_Main:OnShow()
  self.ButtonList = self.System:GetPauseButtonList()
  self.FeatureList = self.System:GetPauseFeatureList()
  self.FeatureInfoKey = self.System:GetPauseFeatureKey()
  if self.FeatureInfoKey then
    self:SetWidgetLuaBindingValue("Overlay_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Info_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Overlay_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Info_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self.WidgetBP.List_Main:BP_SetListItems(#self.ButtonList)
  self.WidgetBP.LIst_Buttom:BP_SetListItems(#self.FeatureList)
  self:RefreshDisabledToast()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.UpdateInputDevice)
  self:UpdateInputDevice(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_ConfirmAndPauseUI_Main:RefreshDisabledToast()
  local DataModule = self:GetOtherSubModule("BattleTutorialInfo")
  local DataSystem = DataModule and DataModule:GetSubModuleSystem("BattleTutorialInfoDataSystem") or nil
  if nil == DataSystem or nil == DataSystem.IsAdaptiveSystemEnable then
    if not self.DisabledToastMissingLogged then
      self.DisabledToastMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main:RefreshDisabledToast BattleTutorialInfoDataSystem nil")
    end
    self:SetWidgetLuaBindingValue("UMG_ConfirmAndPauseUI_Toast_Disabled_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  if not DataSystem:IsCurrentBattleFieldDisableAdaptive() then
    self:SetWidgetLuaBindingValue("UMG_ConfirmAndPauseUI_Toast_Disabled_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  if DataSystem:IsAdaptiveSystemEnable() then
    self:SetWidgetLuaBindingValue("UMG_ConfirmAndPauseUI_Toast_Disabled_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local Config = self.System and self.System.SubModuleConfig
  local TextID = Config and Config.DisabledToastTextID
  if type(TextID) ~= "number" or TextID <= 0 then
    _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main:RefreshDisabledToast DisabledToastTextID nil")
  else
    self:SetWidgetLuaBindingLocalizedText("UMG_ConfirmAndPauseUI_Toast_Disabled_Text_Limit_Text", TextID)
  end
  self:SetWidgetLuaBindingValue("UMG_ConfirmAndPauseUI_Toast_Disabled_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ConfirmAndPauseUI_Main:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_ConfirmAndPauseUI_Main:OnMainViewInitialized(DelegateID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local Enum = self.ButtonList[Index]
  local IconPath = self.System.SubModuleConfig.MainIconPath[Enum]
  local TransID = self.System.PauseButtonTextMap[Enum]
  if TransID then
    Widget.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TransID))
  else
    _SP.Logger.LogWarn(string.format("c_UMG_ConfirmAndPauseUI_Main:OnMainViewInitialized text id nil, Enum:%s", tostring(Enum)))
  end
  self.IconLoad:LoadIcon(IconPath, self, self.OnLoadIcon, true, Index, "Img_Icon")
  Widget.SPTextBlock_Title:SetRenderOpacity(0.8)
  Widget.CanvasPanel_Color:SetRenderOpacity(0.7)
  Widget.Img_Icon:SetRenderOpacity(0.7)
  self.MainBtnBind[Index] = {}
  self.MainBtnBind[Index].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.MainBtn_OnClicked, Enum)
  self.MainBtnBind[Index].Hover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnHovered, self, self.MainBtn_OnHovered, Index)
  self.MainBtnBind[Index].Unhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnUnhovered, self, self.MainBtn_OnUnhovered, Index)
  self.MainBtnBind[Index].Pressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnPressed, self, self.MainBtn_OnPressed, Index)
  self.MainBtnBind[Index].Released = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnReleased, self, self.MainBtn_OnReleased, Index)
end

function c_UMG_ConfirmAndPauseUI_Main:OnMainViewReleased(DelegateID, Index, Widget)
  self:ClearMainBind(Index + 1)
end

function c_UMG_ConfirmAndPauseUI_Main:ClearMainBind(Index)
  if self.MainBtnBind[Index] then
    if self.MainBtnBind[Index].Click then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainBtnBind[Index].Click)
    end
    if self.MainBtnBind[Index].Hover then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainBtnBind[Index].Hover)
    end
    if self.MainBtnBind[Index].Unhovered then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainBtnBind[Index].Unhovered)
    end
    if self.MainBtnBind[Index].Pressed then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainBtnBind[Index].Pressed)
    end
    if self.MainBtnBind[Index].Released then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainBtnBind[Index].Released)
    end
    self.MainBtnBind[Index] = nil
  end
end

function c_UMG_ConfirmAndPauseUI_Main:OnFeatureInfoClicked()
  local FeatrueInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatrueInfoModule then
    FeatrueInfoModule:ShowFeatureInfo(self.FeatureInfoKey)
  end
end

function c_UMG_ConfirmAndPauseUI_Main:MainBtn_OnClicked(DelegateID, Enum)
  self.System:ExcuteMainBtnEvent(Enum)
end

function c_UMG_ConfirmAndPauseUI_Main:MainBtn_OnHovered(DelegateID, Index)
  local Widget = self.WidgetBP.List_Main:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  Widget.SPTextBlock_Title:SetRenderOpacity(1)
  Widget.CanvasPanel_Color:SetRenderOpacity(1)
  Widget.Img_Icon:SetRenderOpacity(1)
end

function c_UMG_ConfirmAndPauseUI_Main:MainBtn_OnUnhovered(DelegateID, Index)
  local Widget = self.WidgetBP.List_Main:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  Widget.SPTextBlock_Title:SetRenderOpacity(0.8)
  Widget.CanvasPanel_Color:SetRenderOpacity(0.7)
  Widget.Img_Icon:SetRenderOpacity(0.7)
end

function c_UMG_ConfirmAndPauseUI_Main:MainBtn_OnPressed(DelegateID, Index)
  local Widget = self.WidgetBP.List_Main:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  Widget.CP_Main:SetRenderOpacity(0.6)
end

function c_UMG_ConfirmAndPauseUI_Main:MainBtn_OnReleased(DelegateID, Index)
  local Widget = self.WidgetBP.List_Main:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  Widget.CP_Main:SetRenderOpacity(1)
end

function c_UMG_ConfirmAndPauseUI_Main:OnButtomViewInitialized(DelegateID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local Enum = self.FeatureList[Index]
  local TransID = self.System.SubModuleConfig.ButtomTransID[Enum]
  Widget.SPTextBlock_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TransID))
  local Key = self.System.SubModuleConfig.ButtomGamepadKey[Enum]
  local OperateText = _SP.RichTextUtil.TryRichTextConversation(Key)
  Widget.Key:SetText(OperateText)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    Widget.Key:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Key:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local IconPath = self.System.SubModuleConfig.ButtomIconPath[Enum]
  self.IconLoad:LoadIcon(IconPath, self, self.OnLoadIcon, false, Index, "Image_Icon")
  self.ButtomBtnBind[Index] = {}
  self.ButtomBtnBind[Index].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnClicked, self, self.ButtomBtn_OnClicked, Enum)
  self.ButtomBtnBind[Index].Hover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnHovered, self, self.ButtomBtn_OnHovered, Index)
  self.ButtomBtnBind[Index].Unhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnUnhovered, self, self.ButtomBtn_OnUnhovered, Index)
  self.ButtomBtnBind[Index].Pressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnPressed, self, self.ButtomBtn_OnPressed, Index)
  self.ButtomBtnBind[Index].Released = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnReleased, self, self.ButtomBtn_OnReleased, Index)
end

function c_UMG_ConfirmAndPauseUI_Main:ButtomBtn_OnClicked(DelegateID, Enum)
  self.System:ExcuteButtomBtnEvent(Enum)
end

function c_UMG_ConfirmAndPauseUI_Main:ButtomBtn_OnHovered(DelegateID, Index)
end

function c_UMG_ConfirmAndPauseUI_Main:ButtomBtn_OnUnhovered(DelegateID, Index)
end

function c_UMG_ConfirmAndPauseUI_Main:ButtomBtn_OnPressed(DelegateID, Index)
  local Widget = self.WidgetBP.LIst_Buttom:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  local Args = {
    WidgetBP = Widget,
    AnimationName = "Click",
    bIsReusable = false,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_ConfirmAndPauseUI_Main:ButtomBtn_OnReleased(DelegateID, Index)
  local Widget = self.WidgetBP.LIst_Buttom:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  local Args = {
    WidgetBP = Widget,
    AnimationName = "Click",
    bIsReusable = false,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Reverse
    }
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_ConfirmAndPauseUI_Main:OnButtomViewReleased(DelegateID, Index, Widget)
  self:ClearButtomBind(Index + 1)
end

function c_UMG_ConfirmAndPauseUI_Main:ClearButtomBind(Index)
  if self.ButtomBtnBind[Index] then
    if self.ButtomBtnBind[Index].Click then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtomBtnBind[Index].Click)
    end
    if self.ButtomBtnBind[Index].Hover then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtomBtnBind[Index].Hover)
    end
    if self.ButtomBtnBind[Index].Unhovered then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtomBtnBind[Index].Unhovered)
    end
    if self.ButtomBtnBind[Index].Pressed then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtomBtnBind[Index].Pressed)
    end
    if self.ButtomBtnBind[Index].Released then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtomBtnBind[Index].Released)
    end
    self.ButtomBtnBind[Index] = nil
  end
end

function c_UMG_ConfirmAndPauseUI_Main:OnLoadIcon(Texture, bIsMain, Index, ChildName)
  if not Texture then
    return
  end
  local List = bIsMain and self.WidgetBP.List_Main or self.WidgetBP.LIst_Buttom
  local Widget = List:GetEntryWidgetFromItem(Index - 1)
  if Widget and Widget[ChildName] then
    Widget[ChildName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_ConfirmAndPauseUI_Main:BindEvent_UMG_Info_Btn_Info_Cilck_OnClicked()
end

function c_UMG_ConfirmAndPauseUI_Main:BindEvent_UMG_Close_Close_Btn_OnClicked()
  self.System:TryContinue()
end

function c_UMG_ConfirmAndPauseUI_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Close_Close_Btn_OnClicked()
  return true
end

function c_UMG_ConfirmAndPauseUI_Main:UpdateInputDevice(DeviceType)
  local LIst_Buttom = self.WidgetBP.LIst_Buttom
  local Num = LIst_Buttom:GetEntryListNum()
  for Index = 1, Num do
    local Widget = LIst_Buttom:GetEntryWidgetFromItem(Index - 1)
    if Widget then
      if 2 == DeviceType then
        Widget.Key:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Key:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  if 2 == DeviceType then
    self:SetWidgetLuaBindingValue("UMG_Close_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_Close_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ConfirmAndPauseUI_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    if self:CheckBtnValid(_SP.DataManager.DataEnumTypeConfig.PauseFeature.Setting) then
      self.System:ExcuteButtomBtnEvent(_SP.DataManager.DataEnumTypeConfig.PauseFeature.Setting)
      _SP.AudioUtil.PlayAudioAt2DSync(14005)
      return true
    end
    return false
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
    if self:CheckBtnValid(_SP.DataManager.DataEnumTypeConfig.PauseFeature.Unstuck) then
      self.System:ExcuteButtomBtnEvent(_SP.DataManager.DataEnumTypeConfig.PauseFeature.Unstuck)
      _SP.AudioUtil.PlayAudioAt2DSync(14005)
      return true
    end
    return false
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
    if self:CheckBtnValid(_SP.DataManager.DataEnumTypeConfig.PauseFeature.Camera) then
      self.System:ExcuteButtomBtnEvent(_SP.DataManager.DataEnumTypeConfig.PauseFeature.Camera)
      _SP.AudioUtil.PlayAudioAt2DSync(14005)
      return true
    end
    return false
  end
  return false
end

function c_UMG_ConfirmAndPauseUI_Main:CheckBtnValid(Enum)
  for k, v in pairs(self.FeatureList) do
    if v == Enum then
      return true
    end
  end
  return false
end

function c_UMG_ConfirmAndPauseUI_Main:AddChild(SlotName, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main:AddChild Widget is nil")
    return
  end
  if not self.WidgetBP[SlotName] then
    _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main:AddChild Slot:%q is nil", SlotName)
    return
  end
  local Slot = self.WidgetBP[SlotName]:AddChild(Widget)
end

return c_UMG_ConfirmAndPauseUI_Main
