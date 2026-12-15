local c_UMG_AffinityUI_Dialogue = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Dialogue:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    DialogueMessage_Item_UMG_Affinity_UI_Dialogue_Prompts_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessage_Item_UMG_Affinity_UI_Dialogue_Prompts_Item02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    DialogueMessage_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessage_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    DialogueMessage_Item_Schedule_Item_V2_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    DialogueMessage_Item_Schedule_Item_V2_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._SendGiftUISystem = self.ParentSubModule:GetSendGiftUISystem()
  self._AffinityModule = self:GetOtherSubModule("Affinity")
  self._PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self._PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Dialogue:OnInitialize PlayerDetailDataModule is nil")
  end
  self._BtnClickHandle = {}
  self._BtnHoverHandle = {}
  self._GoodMoodInitHandle = {}
  self._OpepartionPromptEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Interacting.BP_OnEntryInitialized, self, self.OnOpepartionPromptInitialized)
  self._OpepartionPromptEntryReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Interacting.BP_OnEntryReleased, self, self.OnOpepartionPromptReleased)
  self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = UE.ESlateVisibility.Collapsed
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("DialogueMessage_Item_Schedule_Item_V2_Text_Level_Text", 1951000228)
end

function c_UMG_AffinityUI_Dialogue:OnUnInitialize()
  self._SendGiftUISystem = nil
  self._PlayerDetailDataModule = nil
  for _, v in pairs(self._BtnClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self._BtnClickHandle = nil
  for _, v in pairs(self._BtnHoverHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self._BtnHoverHandle = nil
  if self._OpepartionPromptEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryInitHandle)
    self._OpepartionPromptEntryInitHandle = nil
  end
  if self._OpepartionPromptEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryReleasedHandle)
    self._OpepartionPromptEntryReleasedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_AffinityUI_Dialogue:OnShow()
  _SP.Logger.Log("[DialogueUI]c_UMG_AffinityUI_Dialogue:OnShow")
  self.CurSelectedIndex = nil
  self.LastSelectedIndex = nil
  self._CharacterName = _SP.MultiLanguageManager:GetLanguageTransData(self._AffinityModule:GetAffinityCharacterName(self._SendGiftUISystem:GetCurrentCharacterID()))
  self:OnBindEvent()
  self:OnAffinityDataInit()
  if self._SendGiftUISystem then
    self._SendGiftUISystem:ReqEnterSendGiftFlow()
  end
  if self._CurrentUIAffinityProgressData and self._AffinityModule then
    local UniqueID = self._CurrentUIAffinityProgressData.UniqueID
    local AffinityEventType = _SP.DataManager.DataEnumTypeConfig.AffinityEventType.Chat
    local EventCount = 1
    local EventParam = 0
    self._AffinityModule:ReqTriggerAffinityEvent(UniqueID, AffinityEventType, EventCount, EventParam)
    local AffinityData = self._AffinityModule:GetAffinityData(UniqueID)
    if AffinityData then
      self.IsTempAssistantPos = AffinityData.AssistantPos <= 0
    else
      _SP.Logger.LogWarn("c_UMG_AffinityUI_Dialogue:OnShow AffinityData is nil! UniqueID:%s", UniqueID)
      self.IsTempAssistantPos = false
    end
  else
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Dialogue:OnShow _CurrentUIAffinityProgressData or _AffinityModule is nil!")
    return
  end
  if self.IsTempAssistantPos then
    self.ItemBum = 2
  else
    self.ItemBum = 3
  end
  self.WidgetBP.UniFallView_Interacting:BP_ResetItems(self.ItemBum)
end

function c_UMG_AffinityUI_Dialogue:OnHidden()
  self.CurSelectedIndex = nil
  self.LastSelectedIndex = nil
  self.IsTempAssistantPos = false
  for i = 1, self.ItemBum do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    if Widget then
      local args = {
        WidgetBP = Widget,
        AnimationName = "Hover_Out",
        AnimationParams = {
          PlayMode = UE.EUMGSequencePlayMode.Forward
        }
      }
      self:PlayUserWidgetAnimation(args)
      Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self:OnUnBindEvent()
end

function c_UMG_AffinityUI_Dialogue:OnBindEvent()
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self._OnInputDeviceChanged)
  self.DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if self._SendGiftUISystem then
    self._RequestAffinityChangedDelegateID = self._SendGiftUISystem:RegisterOnAffinityGiftUISystemDataChanged(self, self._OnRequestAffinityChanged)
  end
end

function c_UMG_AffinityUI_Dialogue:OnUnBindEvent()
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
  if self._RequestAffinityChangedDelegateID then
    self._SendGiftUISystem:UnRegisterOnAffinityGiftUISystemDataChanged(self._RequestAffinityChangedDelegateID)
    self._RequestAffinityChangedDelegateID = nil
  end
  if self._GoodMoodInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._GoodMoodInitHandle)
    self._GoodMoodInitHandle = nil
  end
  for _, v in pairs(self._BtnClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  for _, v in pairs(self._BtnHoverHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
end

function c_UMG_AffinityUI_Dialogue:_OnRequestAffinityChanged()
  if not self.bIsShow then
    return
  end
  self:OnAffinityDataInit()
end

function c_UMG_AffinityUI_Dialogue:OnAffinityDataInit()
  if not self._SendGiftUISystem then
    _SP.Logger.LogError("c_UMG_AffinityUI_Dialogue:OnAffinityDataInit SendGiftUISystem nil!")
    return
  end
  self._CurrentUIAffinityProgressData = self._SendGiftUISystem:GetCurrentUIAffinityProgressData()
  if not self._CurrentUIAffinityProgressData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Dialogue:OnAffinityDataInit GetCurrentUIAffinityProgressData nil!")
    return
  end
  if not self._CurrentUIAffinityProgressData.bValid then
    _SP.Logger.LogError("c_UMG_AffinityUI_Dialogue:OnAffinityDataInit self._CurrentUIAffinityProgressData.bValid is nil!")
  end
  if self.WidgetBP.DialogueMessage_Item.AffinityStageIcon[self._CurrentUIAffinityProgressData.Stage] then
    self.WidgetBP.DialogueMessage_Item.Schedule_Item_V2.Image_IconColor:SetBrushFromTexture(self.WidgetBP.DialogueMessage_Item.AffinityStageIcon[self._CurrentUIAffinityProgressData.Stage])
  else
    self.WidgetBP.DialogueMessage_Item.Schedule_Item_V2.Image_IconColor:SetBrushFromTexture(self.WidgetBP.DialogueMessage_Item.AffinityStageIcon[#self.WidgetBP.DialogueMessage_Item.AffinityStageIcon])
    _SP.Logger.LogError("c_UMG_AffinityUI_Dialogue:OnShow self._CurrentUIAffinityProgressData.Stage error %s!", self._CurrentUIAffinityProgressData.Stage)
  end
  self:SetWidgetLuaBindingValue("DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_Text", tostring(self._CurrentUIAffinityProgressData.Level or -1))
  if self._CurrentUIAffinityProgressData.bMaxLevel then
    self:SetWidgetLuaBindingLocalizedText("DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.ViewText_MaxLevel)
  elseif 0 ~= self._CurrentUIAffinityProgressData.BreakTaskID and self._CurrentUIAffinityProgressData.bNeedFinishTask then
    self:SetWidgetLuaBindingLocalizedText("DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.ViewText_Upperlimit)
  else
    self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text = self._CurrentUIAffinityProgressData.CurrentExp .. "/" .. self._CurrentUIAffinityProgressData.MaxExp
  end
  self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_Title_Text = self._CharacterName
  self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_HorizontalBox_Grade_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_Overlay_Label_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_PB_Affinity_Percent = self._CurrentUIAffinityProgressData.Progress
  self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = 0
  if 0 ~= self._CurrentUIAffinityProgressData.BreakTaskID and self._CurrentUIAffinityProgressData.bNeedFinishTask then
    self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_SizeBox_UpTips_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:SetWidgetLuaBindingLocalizedText("DialogueMessage_Item_Schedule_Item_V2_SPTextBlock_InformationPrompt_Text", self.ParentSubModule.SubModuleConfig.LocID.ViewText_UpperlimitHint)
  else
    self.WidgetBinding.DialogueMessage_Item_Schedule_Item_V2_SizeBox_UpTips_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.WidgetBinding.DialogueMessage_Item_UMG_Affinity_UI_Dialogue_Prompts_Item02_Visibility = UE.ESlateVisibility.Collapsed
  self._CharacterRemainingExtraGiftTimes = self._SendGiftUISystem:GetCharacterRemainingExtraGiftTimes()
  self._BCharacterGoodMood = self._CharacterRemainingExtraGiftTimes > 0
  if self._BCharacterGoodMood then
    self.WidgetBinding.DialogueMessage_Item_UMG_Affinity_UI_Dialogue_Prompts_Item_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if self._GoodMoodInitHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._GoodMoodInitHandle)
    end
    self._GoodMoodInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.DialogueMessage_Item.UMG_Affinity_UI_Dialogue_Prompts_Item.UniFallView_Text.BP_OnEntryInitialized, self, self._GoodMoodInitialized)
    self.WidgetBP.DialogueMessage_Item.UMG_Affinity_UI_Dialogue_Prompts_Item.SW_Icon:SetActiveWidgetIndex(0)
    local Args = {
      WidgetBP = self.WidgetBP.DialogueMessage_Item.UMG_Affinity_UI_Dialogue_Prompts_Item,
      AnimationName = "Icon_Loop",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward,
        RestoreState = false,
        NumLoopsToPlay = 0
      }
    }
    self:PlayUserWidgetAnimation(Args)
    self.WidgetBP.DialogueMessage_Item.UMG_Affinity_UI_Dialogue_Prompts_Item.UniFallView_Text:BP_SetListItems(1)
    self.WidgetBP.DialogueMessage_Item.UMG_Affinity_UI_Dialogue_Prompts_Item.Image_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.DialogueMessage_Item.Image:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBinding.DialogueMessage_Item_UMG_Affinity_UI_Dialogue_Prompts_Item_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.DialogueMessage_Item.Image:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_Dialogue:BindEvent_DialogueMessage_Item_Schedule_Item_V2_Button_Click_OnClicked()
  self._SendGiftUISystem:OnRequestTrackBreakTask()
end

function c_UMG_AffinityUI_Dialogue:_GoodMoodInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_AffinityUI_Dialogue:_GoodMoodInitialized Widgetis nil Index: %d", Index)
    return
  end
  local NPCGoodMoodTrans = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_NPCGoodMood)
  local NPCGoodMoodStr = UE.USPFunctionLibrary.FormatText_CPP(NPCGoodMoodTrans, self._CharacterName)
  if Widget.SPTextBlock_Describe then
    Widget.SPTextBlock_Describe:SetText(NPCGoodMoodStr)
  end
end

function c_UMG_AffinityUI_Dialogue:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent")
  if not self._SendGiftUISystem then
    _SP.Logger.LogError("c_UMG_AffinityUI_Dialogue:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent SendGiftUISystem nil!")
    return
  end
  self:_ReportMutual("3")
  self._SendGiftUISystem:ReqExitSendGiftFlow()
end

function c_UMG_AffinityUI_Dialogue:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_W then
      self:IndexUp()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_S then
      self:IndexDown()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
      self:IndexClick()
      return true
    end
  end
  return false
end

function c_UMG_AffinityUI_Dialogue:_OnInputDeviceChanged(DeviceType)
  self.DeviceType = DeviceType
  if 1 == DeviceType then
  elseif 2 == DeviceType then
  elseif 3 == DeviceType then
  end
  if 3 ~= DeviceType then
    for i = 1, self.ItemBum do
      local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
      if Widget then
        if 1 == DeviceType then
          Widget.SPRichTextBlock_114:SetText("<img id=\"F\"/>")
        elseif 2 == DeviceType then
          Widget.SPRichTextBlock_114:SetText("<img id=\"Gamepad_FaceButton_Bottom\"/>")
        end
      end
    end
  end
end

function c_UMG_AffinityUI_Dialogue:OnOpepartionPromptInitialized(DeleID, Index, Widget)
  Index = Index + 1
  _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:OnOpepartionPromptInitialized Index: %s", tostring(Index))
  if not Widget then
    _SP.Logger.LogError("c_UMG_AffinityUI_Dialogue:OnOpepartionPromptInitialized Widgetis nil Index: %s", tostring(Index))
    return
  end
  if self._BtnHoverHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._BtnHoverHandle[Index])
  end
  self._BtnHoverHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnHovered, self, function()
    _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:OnOpepartionPromptInitialized OnHovered Index: %s self.CurSelectedIndex: %s", tostring(Index), tostring(self.CurSelectedIndex))
    if self.CurSelectedIndex ~= Index then
      self.CurSelectedIndex = Index
      self:ProcessAnimItem()
    end
  end)
  Widget.Txt_scroll:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001013))
  if self.IsTempAssistantPos then
    if self._BtnClickHandle[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self._BtnClickHandle[Index])
    end
    if 1 == Index then
      Widget.Image_Icon:SetBrushFromTexture(self.WidgetBP.DialogueIcon[1])
      Widget.TextBlock_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000044))
      self._BtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, function()
        _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:OnOpepartionPromptInitialized OnClicked Index: %s", tostring(Index))
        self:_GiftGiving()
      end)
    elseif 2 == Index then
      Widget.Image_Icon:SetBrushFromTexture(self.WidgetBP.DialogueIcon[3])
      Widget.TextBlock_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000046))
      self._BtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, function()
        _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:OnOpepartionPromptInitialized OnClicked Index: %s", tostring(Index))
        self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
      end)
    end
  else
    Widget.Image_Icon:SetBrushFromTexture(self.WidgetBP.DialogueIcon[Index])
    if self._BtnClickHandle[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self._BtnClickHandle[Index])
    end
    if 1 == Index then
      Widget.TextBlock_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000044))
      self._BtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, function()
        _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:OnOpepartionPromptInitialized OnClicked Index: %s", tostring(Index))
        self:_GiftGiving()
      end)
    elseif 2 == Index then
      Widget.TextBlock_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000045))
      self._BtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, function()
        _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:OnOpepartionPromptInitialized OnClicked Index: %s", tostring(Index))
        self:_ChangeAssistant()
      end)
    elseif 3 == Index then
      Widget.TextBlock_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000046))
      self._BtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, function()
        _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:OnOpepartionPromptInitialized OnClicked Index: %s", tostring(Index))
        self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
      end)
    end
  end
  if 1 == self.DeviceType then
    Widget.SPRichTextBlock_114:SetText("<img id=\"F\"/>")
    Widget.SPRichTextBlock_114:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif 2 == self.DeviceType then
    Widget.SPRichTextBlock_114:SetText("<img id=\"Gamepad_FaceButton_Bottom\"/>")
    Widget.SPRichTextBlock_114:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.SPRichTextBlock_114:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Overlay_Choose:SetRenderOpacity(0)
  Widget.Overlay_Hover:SetRenderOpacity(0)
  if not self.CurSelectedIndex then
    self:InitIndex()
  end
end

function c_UMG_AffinityUI_Dialogue:OnOpepartionPromptReleased(DelegateID, Index, Widget)
  local args = {
    WidgetBP = Widget,
    AnimationName = "Hover_Out",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(args)
  Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_AffinityUI_Dialogue:InitIndex()
  self.CurSelectedIndex = 1
  self.LastSelectedIndex = 1
  self:AnimItemIn(self.CurSelectedIndex)
end

function c_UMG_AffinityUI_Dialogue:IndexUp()
  if self.LastSelectedIndex <= 1 then
    self.CurSelectedIndex = self.ItemBum
  else
    self.CurSelectedIndex = self.CurSelectedIndex - 1
  end
  self:ProcessAnimItem()
end

function c_UMG_AffinityUI_Dialogue:IndexDown()
  if self.LastSelectedIndex >= self.ItemBum then
    self.CurSelectedIndex = 1
  else
    self.CurSelectedIndex = self.CurSelectedIndex + 1
  end
  self:ProcessAnimItem()
end

function c_UMG_AffinityUI_Dialogue:IndexClick()
  if 1 ~= self.DeviceType or not self.CurSelectedIndex then
    return
  end
  local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.CurSelectedIndex - 1)
  if Widget and Widget.Button_Item and Widget.Button_Item.OnClicked and Widget.Button_Item.OnClicked.Broadcast then
    Widget.Button_Item.OnClicked:Broadcast()
    _SP.AudioUtil.PlayAudioAt2DSync(14359)
  end
end

function c_UMG_AffinityUI_Dialogue:ProcessAnimItem()
  _SP.Logger.LogWithGFrameNumber("[DialogueUI]c_UMG_AffinityUI_Dialogue:ProcessAnimItem self.CurSelectedIndex: %s self.LastSelectedIndex: %s", tostring(self.CurSelectedIndex), tostring(self.LastSelectedIndex))
  if self.CurSelectedIndex and self.LastSelectedIndex then
    self:AnimItemIn(self.CurSelectedIndex)
    self:AnimItemOut(self.LastSelectedIndex)
    self.LastSelectedIndex = self.CurSelectedIndex
  end
end

function c_UMG_AffinityUI_Dialogue:AnimItemIn(Index)
  local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    self:StopUserWidgetAnimation(Widget, "Hover_In")
    self:StopUserWidgetAnimation(Widget, "Hover_Out")
    local args = {
      WidgetBP = Widget,
      AnimationName = "Hover_In",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    }
    self:PlayUserWidgetAnimation(args)
  end
end

function c_UMG_AffinityUI_Dialogue:AnimItemOut(Index)
  local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    self:StopUserWidgetAnimation(Widget, "Hover_In")
    self:StopUserWidgetAnimation(Widget, "Hover_Out")
    local args = {
      WidgetBP = Widget,
      AnimationName = "Hover_Out",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    }
    self:PlayUserWidgetAnimation(args)
  end
end

function c_UMG_AffinityUI_Dialogue:_ReportMutual(ButtonName)
  if not self._AffinityModule or not self._CurrentUIAffinityProgressData then
    return
  end
  self._AffinityModule:TrackDataReport_Affinity_Mutual({
    button_name = ButtonName,
    fav_character_id = self._SendGiftUISystem and self._SendGiftUISystem:GetCurrentCharacterID() or 0,
    favorability_stage = self._CurrentUIAffinityProgressData.Stage or 0,
    favorability_level = self._CurrentUIAffinityProgressData.Level or 0
  })
end

function c_UMG_AffinityUI_Dialogue:_GiftGiving()
  _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:_GiftGiving")
  self:_ReportMutual("1")
  if self._SendGiftUISystem then
    self._SendGiftUISystem:OpenGiftGivingUI()
  else
    _SP.Logger.LogError("c_UMG_AffinityUI_Dialogue:_GiftGiving self._SendGiftUISystem is nil!")
  end
end

function c_UMG_AffinityUI_Dialogue:_ChangeAssistant()
  _SP.Logger.LogFormat("c_UMG_AffinityUI_Dialogue:_ChangeAssistant")
  self:_ReportMutual("2")
  local SwtichParams = {
    CharacterID = self._SendGiftUISystem:GetCurrentCharacterID()
  }
  _SP.SystemFunctionController:SwitchMutexGroup("AffinityMainUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SetAssistant", SwtichParams)
end

return c_UMG_AffinityUI_Dialogue
