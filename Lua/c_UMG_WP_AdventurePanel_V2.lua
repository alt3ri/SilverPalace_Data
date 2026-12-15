local c_UMG_WP_AdventurePanel_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_AdventurePanel_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Vis_Arrow = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Handle_Key_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Handle_Key_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Handle_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.DialogIndex = 0
  self.DialogList = {}
  self.Options = {}
  self.bAddNewDialog = false
  self.MainSystem = self.ParentSubModule.SubSystems.AdventureUIMain
  self:RegisterHandle()
  self:SetWidgetLuaBindingLocalizedText("Handle_Key_UMG_InputPrompt_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Handle_Key_Text_InputPrompt_Text", 1910000285)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_WP_AdventurePanel_V2:OnUnInitialize()
  self:UnRegisterHandle()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_WP_AdventurePanel_V2:RegisterHandle()
  self.DialogClickHandle = {}
  self.DialogInit_ViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Dialogue.BP_OnEntryInitialized, self, self.OnDialogInitialized)
  self.DialogReleased_ViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Dialogue.BP_OnEntryReleased, self, self.OnDialogReleased)
  self.DialogInitFinish_ViewHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Dialogue.BP_OnListInitFinished, self, self.OnDialogInitFinish)
  self.OptionClickHandle = {}
  self.OptionInit_ViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Select.BP_OnEntryInitialized, self, self.OnOptionInitialized)
  self.OptionFinished_ViewHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Select.BP_OnListInitFinished, self, self.OnSelectListInitFinished)
  self.OptionReleased_ViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Select.BP_OnEntryReleased, self, self.OnOptionReleased)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_WP_AdventurePanel_V2:UnRegisterHandle()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DialogInit_ViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DialogReleased_ViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DialogInitFinish_ViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OptionInit_ViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OptionFinished_ViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OptionReleased_ViewHandle)
  for _, Info in pairs(self.OptionClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Info.Click)
  end
  for _, Info in pairs(self.DialogClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Info)
  end
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
  self.HandleInputDeviceChanged = nil
  if self.AnimTimer then
    self.AnimTimer:UnBind()
  end
end

function c_UMG_WP_AdventurePanel_V2:OnShow()
  self.bInAnim = false
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  if self.AnimTimer then
    self.AnimTimer:UnBind()
  end
  self.AnimTimer = _SP.DeclarationUtil.LuaTimerEvent()
  if self.AnimTimer then
    self.AnimTimer:Bind(self, self.AnimPlay)
  end
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.HUDInfoController = PlatformUIModule:GetWidgetController("WantedPoster_HUDInfo", self.WidgetBP.UMG_WP_HilbertHUDInfo)
  end
end

function c_UMG_WP_AdventurePanel_V2:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.HUDInfoController then
    self.HUDInfoController:Release()
    self.HUDInfoController = nil
  end
end

function c_UMG_WP_AdventurePanel_V2:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_WP_AdventurePanel_V2:OnDialogInitialized(DelegateID, Index, Widget)
  local Info = self.DialogList[self.DialogIndex]
  if not Info then
    _SP.Logger.LogWarn("c_UMG_WP_AdventurePanel_V2: OnDialogInitialized() Info is nil")
    return
  end
  if 1 == Info.SpeakerType then
    Widget.WidgetSwitcher_Line:SetActiveWidgetIndex(0)
    Widget.Img_NameBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif 2 == Info.SpeakerType then
    Widget.WidgetSwitcher_Line:SetActiveWidgetIndex(1)
    Widget.Img_NameBg:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    _SP.Logger.LogWarn("c_UMG_WP_AdventurePanel_V2: OnDialogInitialized() unknown SpeakerType")
    return
  end
  if tonumber(Info.Speaker) == 1911100001 then
    local playerInfo = _SP.NetWork:GetPlayerInfo()
    local playName = "Player"
    if playerInfo then
      playName = playerInfo.role_name
    end
    Widget.Txt_Name:SetText(playName)
  else
    Widget.Txt_Name:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(Info.Speaker)))
  end
  Widget.Txt_Content:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(Info.Content)))
  if self.DialogClickHandle[Index + 1] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DialogClickHandle[Index + 1])
  end
  self.DialogClickHandle[Index + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.Btn_Click_OnButtonClicked)
  if Index + 1 == self.DialogIndex and self.bAddNewDialog then
    Widget.CP_Root:SetRenderOpacity(0)
    Widget:PlayAnimation(Widget.Common_In)
    self.bAddNewDialog = false
  else
    Widget.CP_Root:SetRenderOpacity(1)
  end
end

function c_UMG_WP_AdventurePanel_V2:OnDialogReleased(DelegateID, Index, Widget)
  if self.DialogClickHandle[Index + 1] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DialogClickHandle[Index + 1])
    self.DialogClickHandle[Index + 1] = nil
  end
end

function c_UMG_WP_AdventurePanel_V2:OnDialogInitFinish(DelegateID)
  self.WidgetBP.List_Dialogue:ScrollToBottom(true)
end

function c_UMG_WP_AdventurePanel_V2:OnOptionInitialized(DelegateID, Index, Widget)
  local Info = self.Options[Index + 1]
  if not Info then
    _SP.Logger.LogError("c_UMG_WP_AdventurePanel_V2:OnOptionInitialized Info is nil")
    return
  end
  Widget.Txt_Information:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Info.OptionTitle))
  Widget.InputPrompt.Txt_Key:SetText("<img id=\"Gamepad_FaceButton_Left\"/>")
  self.IconLoader:LoadIcon(Info.OptionIcon, self, self.OnLoadIcon, Widget.Image_Icon)
  if self.OptionClickHandle[Index + 1] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OptionClickHandle[Index + 1].Click)
  end
  self.OptionClickHandle[Index + 1] = {}
  self.OptionClickHandle[Index + 1].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnOptionClick, Index + 1, Widget)
end

function c_UMG_WP_AdventurePanel_V2:OnSelectListInitFinished()
  self.bShowOption = true
  self:ChangeArrowVisibility()
  _SP.UIManager:SwitchFocus(self.WidgetBP.List_Select)
  self.WidgetBP.List_Select:BP_SetSelectedItem(0)
end

function c_UMG_WP_AdventurePanel_V2:OnOptionReleased(DelegateID, Index)
  self.bShowOption = false
  if self.OptionClickHandle[Index + 1] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OptionClickHandle[Index + 1].Click)
  end
  self.OptionClickHandle[Index + 1] = nil
end

function c_UMG_WP_AdventurePanel_V2:OnOptionClick(DelegateID, Index, Widget)
  if self.bInAnim then
    return
  end
  Widget:PlayAnimation(Widget.Select_In)
  self:BeginPlayAnim(0.3, {SelectIndex = Index})
end

function c_UMG_WP_AdventurePanel_V2:AddNewDialog(Info)
  self:AddDialogInternal(Info, 0.5, false)
end

function c_UMG_WP_AdventurePanel_V2:TransToDialog(Info)
  self:AddDialogInternal(Info, 0.4, true)
end

function c_UMG_WP_AdventurePanel_V2:AddDialogInternal(Info, AnimTime, bClearOptions)
  if self.DialogIndex > 0 and self.WidgetBP.List_Dialogue then
    self.WidgetBP.List_Dialogue:ClearItems()
  end
  self.DialogIndex = self.DialogIndex + 1
  self.DialogList[self.DialogIndex] = Info
  if bClearOptions and self.WidgetBP.List_Select then
    self.bShowOption = false
    self.WidgetBP.List_Select:BP_SetListItems(0)
  end
  self:ChangeArrowVisibility()
  self.bAddNewDialog = true
  self.WidgetBP.List_Dialogue:AddItem()
  self:BeginPlayAnim(AnimTime)
  self.WidgetBP.List_Dialogue:ScrollToBottom(true)
end

function c_UMG_WP_AdventurePanel_V2:AddNewOption(Info)
  self:AddOptionInternal(Info)
end

function c_UMG_WP_AdventurePanel_V2:TransToOption(Info)
  self:AddOptionInternal(Info)
  if self.WidgetBP.List_Dialogue then
    self.WidgetBP.List_Dialogue:ScrollToBottom(true)
  end
end

function c_UMG_WP_AdventurePanel_V2:AddOptionInternal(Info)
  self.Options = Info.Options
  local OptionNum = #self.Options
  if self.WidgetBP.List_Select then
    self.WidgetBP.List_Select:BP_SetListItems(OptionNum)
  end
  self:BeginPlayAnim(0.4)
end

function c_UMG_WP_AdventurePanel_V2:ChangeArrowVisibility()
  if self.bShowOption then
    self:SetWidgetLuaBindingValue("Vis_Arrow", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Handle_Key_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local bGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  self:SetWidgetLuaBindingValue("Vis_Arrow", bGamepad and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Handle_Key_Visibility", bGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_AdventurePanel_V2:OnCoreTick(DeltaTime)
  if self.bInAnim and self.AnimTimer then
    self.AnimTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_WP_AdventurePanel_V2:BeginPlayAnim(AnimTime, Params)
  if self.AnimTimer then
    self.bInAnim = true
    self.CallbackParams = Params
    self.AnimTimer:Start(false, AnimTime)
  end
end

function c_UMG_WP_AdventurePanel_V2:AnimPlay()
  self.bInAnim = false
  if self.CallbackParams then
    self.MainSystem:SelectOption(self.CallbackParams)
  end
  self.CallbackParams = nil
end

function c_UMG_WP_AdventurePanel_V2:Btn_Click_OnButtonClicked()
  if self.bInAnim then
    return
  end
  local Obj = self.MainSystem:GetNowDialogObj()
  if not Obj or not Obj:IsDialog() then
    return
  end
  self.MainSystem:FinishShowNowDialog()
end

function c_UMG_WP_AdventurePanel_V2:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType and self.bShowOption and self.WidgetBP.List_Select then
    _SP.UIManager:SwitchFocus(self.WidgetBP.List_Select)
    self.WidgetBP.List_Select:BP_SetSelectedItem(0)
  end
  self:ChangeArrowVisibility()
end

return c_UMG_WP_AdventurePanel_V2
