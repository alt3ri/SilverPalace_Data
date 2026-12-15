local c_UMG_Scenario_AffinityUI_Proccess = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_AffinityUI_Proccess:OnInitialize()
  self.DynamicSkipBlockActive = false
  self.GeneratedVMBindInfo_ReadOnly = {
    DialogueMessag_Item_UMG_Affinity_UI_Dialogue_Prompts_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_UMG_Affinity_UI_Dialogue_Prompts_Item02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Text_Tile_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Text_Tile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_UniFallView_MethodList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Award_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RewardNotice_Item_Image_Quality_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    RewardNotice_Item_Image_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RewardNotice_Item_Image_Quality_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RewardNotice_Item_Image_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RewardNotice_Item_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RewardNotice_Item_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RewardNotice_Item_SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RewardNotice_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Primary_Dark_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Primary_Dark_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Primary_Light_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Primary_Light_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_RewardHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_RewardHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_NoRewardHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_NoRewardHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichText_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Up_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_GiftTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    DialogueMessag_Item_Schedule_Item_V2_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  self.bShowHomeButton = false
  self.InviteModule = self:GetOtherSubModule("AffinityInvite")
  if not self.InviteModule then
    _SP.Logger.LogError("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:OnInitialize AffinityInviteModule is nil!")
    return
  end
  self._SendGiftUISystem = self.InviteModule:GetSendGiftSystem()
  self._AffinityModule = self:GetOtherSubModule("Affinity")
  self._PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self._PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Scenario_AffinityUI_Proccess:OnInitialize PlayerDetailDataModule is nil")
    return
  end
  self._GiftItemListSelected = {}
  self._PreferGiftsData = nil
  self._BtnCountSelected = {}
  self._CurrentUIAffinityProgressData = {}
  self._PreviewUIAffinityProgressData = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._BtnClickHandle = {}
  self._BtnGamepadClickHandle = {}
  self._BtnStateSelected = {}
  self._GiftBtnClickHandle = {}
  self._GiftBtnClickHandleOnGamepad = {}
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Primary_Dark_Key_Console_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Primary_Light_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_NoRewardHint_Text", 1951000113)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Rule_Cell_Text_Info_Text", 1951000002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  self.WidgetBP.RewardNotice_Item.S_Txt_Press:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001025))
  self.TabClickBind = {}
  self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SBar_DeepBg_Percent = 1
  self._OpepartionPromptEntryInitHandle2 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Interacting.BP_OnEntryInitialized, self, self._OnOpepartionPromptInitialized2)
  self._OpepartionPromptEntryReleasedHandle2 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Interacting.BP_OnEntryReleased, self, self._OnOpepartionPromptReleased2)
  self._DialogueBtnHoverHandle = {}
  self._DialogueBtnClickHandle = {}
  self:SetWidgetLuaBindingLocalizedText("DialogueMessag_Item_Schedule_Item_V2_Text_Level_Text", 1951000228)
  self.CommonTop = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if not self.CommonTop then
    _SP.Logger.LogWarn("c_UMG_Scenario_AffinityUI_Proccess:OnInitialize CommonTop is nil")
  end
  self.ItemBum = 1
end

function c_UMG_Scenario_AffinityUI_Proccess:OnUnInitialize()
  self:ReleaseDynamicSkipBlock()
  self:_UnregisterInviteGiftController()
  self:Destroy3DUI()
  self._AffinityModule = nil
  self._PlayerDetailDataModule = nil
  self._GiftItemListSelected = nil
  self._PreferGiftsData = nil
  self._CurrentUIAffinityProgressData = nil
  self._PreviewUIAffinityProgressData = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self._BtnClickHandle = nil
  self._BtnGamepadClickHandle = nil
  self._BtnStateSelected = nil
  self._GiftBtnClickHandle = nil
  self._GiftBtnClickHandleOnGamepad = nil
  if self.ProgressBarAnimEndBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ProgressBarAnimEndBindID)
    self.ProgressBarAnimEndBindID = nil
  end
  self.BShowUpgradeAnim = false
  self.BFirstThanLevelProcess = false
  if self._OpepartionPromptEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryInitHandle)
    self._OpepartionPromptEntryInitHandle = nil
  end
  if self._OpepartionPromptEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryReleasedHandle)
    self._OpepartionPromptEntryReleasedHandle = nil
  end
  if self._OpepartionPromptEntryInitHandle2 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryInitHandle2)
    self._OpepartionPromptEntryInitHandle2 = nil
  end
  if self._OpepartionPromptEntryReleasedHandle2 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryReleasedHandle2)
    self._OpepartionPromptEntryReleasedHandle2 = nil
  end
  for _, v in pairs(self._DialogueBtnHoverHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self._DialogueBtnHoverHandle = nil
  for _, v in pairs(self._DialogueBtnClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self._DialogueBtnClickHandle = nil
end

function c_UMG_Scenario_AffinityUI_Proccess:OnBindEvent()
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self._OnInputDeviceChanged)
  self:_OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self._RequestAffinityChangedDelegateID = self.InviteModule:RegisterOnInviteGiftResultNotified(self, self._OnRequestAffinityChanged)
end

function c_UMG_Scenario_AffinityUI_Proccess:OnUnBindEvent()
  if self._RequestAffinityChangedDelegateID then
    self.InviteModule:UnRegisterOnInviteGiftResultNotified(self._RequestAffinityChangedDelegateID)
    self._RequestAffinityChangedDelegateID = nil
  end
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
  if self._OpepartionPromptEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryInitHandle)
    self._OpepartionPromptEntryInitHandle = nil
  end
  if self._OpepartionPromptEntryInitHandle2 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryInitHandle2)
    self._OpepartionPromptEntryInitHandle2 = nil
  end
  if self._OpepartionPromptEntryReleasedHandle2 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryReleasedHandle2)
    self._OpepartionPromptEntryReleasedHandle2 = nil
  end
  if self._GiftLikeListEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._GiftLikeListEntryInitHandle)
    self._GiftLikeListEntryInitHandle = nil
  end
  for k, v in pairs(self._BtnClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    self._BtnClickHandle[k] = nil
  end
  for k, v in pairs(self._BtnGamepadClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    self._BtnGamepadClickHandle[k] = nil
  end
  for k, v in pairs(self._GiftBtnClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    self._GiftBtnClickHandle[k] = nil
  end
  for k, v in pairs(self._GiftBtnClickHandleOnGamepad) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    self._GiftBtnClickHandleOnGamepad[k] = nil
  end
  if self._GoodMoodTextHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._GoodMoodTextHandle)
    self._GoodMoodTextHandle = nil
  end
  if self._ThreeGiftTextHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ThreeGiftTextHandle)
    self._ThreeGiftTextHandle = nil
  end
  if self._TwoGiftTextHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TwoGiftTextHandle)
    self._TwoGiftTextHandle = nil
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:OnPreviewProgressBarAnimEnd()
  if self.BShowUpgradeAnim then
    self.BShowUpgradeAnim = false
    if self._PreviewUIAffinityProgressData then
      self.WidgetBP.DialogueMessag_Item.Schedule_Item_V2.PB_Affinity_Now:ResetAnimSetting()
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = self._PreviewUIAffinityProgressData.Progress
    end
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:OnAffinityDataInit()
  if not self._AffinityModule then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:OnAffinityDataInit AffinityModule nil!")
    return
  end
  if not self.InviteModule then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:OnAffinityDataInit InviteModule nil!")
    return
  end
  self._CurrentUIAffinityProgressData = self._SendGiftUISystem:GetCurrentUIAffinityProgressData()
  if not self._CurrentUIAffinityProgressData then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:OnAffinityDataInit GetCurrentUIAffinityProgressData nil!")
    return
  end
  self.BFirstThanLevelProcess = false
  if not self._CurrentUIAffinityProgressData.bValid then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:OnAffinityDataInit self._CurrentUIAffinityProgressData.bValid is nil!")
  end
  if self.WidgetBP.DialogueMessag_Item.AffinityStageIcon[self._CurrentUIAffinityProgressData.Stage] then
    self.WidgetBP.DialogueMessag_Item.Schedule_Item_V2.Image_IconColor:SetBrushFromTexture(self.WidgetBP.DialogueMessag_Item.AffinityStageIcon[self._CurrentUIAffinityProgressData.Stage])
  else
    self.WidgetBP.DialogueMessag_Item.Schedule_Item_V2.Image_IconColor:SetBrushFromTexture(self.WidgetBP.DialogueMessag_Item.AffinityStageIcon[#self.WidgetBP.DialogueMessag_Item.AffinityStageIcon])
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:OnShow self._CurrentUIAffinityProgressData.Stage error %s!", self._CurrentUIAffinityProgressData.Stage)
  end
  self:SetWidgetLuaBindingValue("DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_Text", tostring(self._CurrentUIAffinityProgressData.Level or -1))
  if self._CurrentUIAffinityProgressData.bMaxLevel then
    self:SetWidgetLuaBindingLocalizedText("DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.ViewText_MaxLevel)
  elseif 0 ~= self._CurrentUIAffinityProgressData.BreakTaskID and self._CurrentUIAffinityProgressData.bNeedFinishTask then
    self:SetWidgetLuaBindingLocalizedText("DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.ViewText_Upperlimit)
  else
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Info_Text = self._CurrentUIAffinityProgressData.CurrentExp .. "/" .. self._CurrentUIAffinityProgressData.MaxExp
  end
  self:SetWidgetLuaBindingValue("Text_GiftTips_Text", UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1951000032), self._CharacterName))
  self:SetWidgetLuaBindingValue("RichText_Num_Text", UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1951000204), self._SendGiftUISystem:GetCharacterRemainingSendGiftTimes() + self._SendGiftUISystem:GetCharacterRemainingExtraGiftTimes(), self._SendGiftUISystem:GetCharacterMaxSendGiftTimes()))
  self:SetWidgetLuaBindingValue("Text_Up_Text", UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1951000205), self._SendGiftUISystem:GetCharacterRemainingExtraGiftTimes()))
  self:SetWidgetLuaBindingValue("Text_Count_Text", UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1951000033), self._SendGiftUISystem:GetRemainingGiftTimes()))
  self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Title_Text = self._CharacterName
  self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Title_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SBar_DeepBg_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Percent = self._CurrentUIAffinityProgressData.Progress
  self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = 0
  if 0 == self._CurrentUIAffinityProgressData.BreakTaskID or self._CurrentUIAffinityProgressData.bNeedFinishTask then
  else
  end
  if self._GiftLikeListEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._GiftLikeListEntryInitHandle)
  end
  self._CharacterMaxSendGiftTimes = self._SendGiftUISystem:GetCharacterMaxSendGiftTimes()
  self._CharacterRemainingExtraGiftTimes = self._SendGiftUISystem:GetCharacterRemainingExtraGiftTimes()
  self._RemainingGiftTimes = self._SendGiftUISystem:GetRemainingGiftTimes()
  self._EffectiveRemainingGiftTimes = self._SendGiftUISystem:GetEffectiveRemainingGiftTimes()
  self._BCharacterGoodMood = self._CharacterRemainingExtraGiftTimes > 0
  if self._BCharacterGoodMood then
    self.WidgetBinding.DialogueMessag_Item_UMG_Affinity_UI_Dialogue_Prompts_Item_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.DialogueMessag_Item.UMG_Affinity_UI_Dialogue_Prompts_Item.SW_Icon:SetActiveWidgetIndex(0)
    local Args = {
      WidgetBP = self.WidgetBP.DialogueMessag_Item.UMG_Affinity_UI_Dialogue_Prompts_Item,
      AnimationName = "Icon_Loop",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward,
        RestoreState = false,
        NumLoopsToPlay = 0
      }
    }
    self:PlayUserWidgetAnimation(Args)
    if self._GoodMoodTextHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._GoodMoodTextHandle)
    end
    self._GoodMoodTextHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.DialogueMessag_Item.UMG_Affinity_UI_Dialogue_Prompts_Item.UniFallView_Text.BP_OnEntryInitialized, self, self._GoodMoodTextInitialized)
    self.WidgetBP.DialogueMessag_Item.UMG_Affinity_UI_Dialogue_Prompts_Item.UniFallView_Text:BP_ResetItems(1)
    self.WidgetBP.DialogueMessag_Item.UMG_Affinity_UI_Dialogue_Prompts_Item.Image_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBinding.DialogueMessag_Item_UMG_Affinity_UI_Dialogue_Prompts_Item02_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.DialogueMessag_Item.UMG_Affinity_UI_Dialogue_Prompts_Item02.SW_Icon:SetActiveWidgetIndex(1)
    if self._ThreeGiftTextHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ThreeGiftTextHandle)
    end
    self._ThreeGiftTextHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.DialogueMessag_Item.UMG_Affinity_UI_Dialogue_Prompts_Item02.UniFallView_Text.BP_OnEntryInitialized, self, self._ThreeGiftTextInitialized)
    self.WidgetBP.DialogueMessag_Item.UMG_Affinity_UI_Dialogue_Prompts_Item02.UniFallView_Text:BP_ResetItems(3)
    self.WidgetBP.DialogueMessag_Item.UMG_Affinity_UI_Dialogue_Prompts_Item02.Image_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.DialogueMessag_Item.Image:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBinding.DialogueMessag_Item_UMG_Affinity_UI_Dialogue_Prompts_Item_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.DialogueMessag_Item_UMG_Affinity_UI_Dialogue_Prompts_Item02_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.DialogueMessag_Item.Image:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self._OpepartionPromptEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryInitHandle)
  end
  self._OpepartionPromptEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_AwardItem.BP_OnEntryInitialized, self, self._OnOpepartionPromptInitialized)
  self._BagGiftItemList = self._SendGiftUISystem:GetBagGiftItemList()
  local BagGiftItemListCount = #self._BagGiftItemList
  if self.GiftState and self.GiftState.bCanSendGift == true and BagGiftItemListCount > 0 then
    self.WidgetBP.UniFallView_AwardItem:BP_ResetItems(#self._BagGiftItemList)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  end
  if BagGiftItemListCount <= 0 then
    self.WidgetBinding.SPTextBlock_RewardHint_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CanvasPanel_Award_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.SPTextBlock_NoRewardHint_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.SPTextBlock_RewardHint_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CanvasPanel_Award_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.SPTextBlock_NoRewardHint_Visibility = UE.ESlateVisibility.Collapsed
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_RewardHint_Text", self.ParentSubModule.SubModuleConfig.LocID.ViewText_RewardHint)
  end
  if BagGiftItemListCount <= 0 then
    self:SetWidgetLuaBindingLocalizedText("DialogueMessag_Item_Text_Tile_Text", 1951000160)
    self.WidgetBinding.DialogueMessag_Item_Text_Tile_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.DialogueMessag_Item_UniFallView_MethodList_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if self.TabInitHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle)
      self.TabInitHandle = nil
    end
    self.TabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.DialogueMessag_Item.UniFallView_MethodList.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
    self.WidgetBP.DialogueMessag_Item.UniFallView_MethodList:BP_SetListItems(1)
    self.WidgetBP.DialogueMessag_Item:PlayAnimation("MethodList_In")
  else
    self.WidgetBinding.DialogueMessag_Item_Text_Tile_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.DialogueMessag_Item_UniFallView_MethodList_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:OnTabEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_Scenario_AffinityUI_Proccess:OnTabEntryInitialized Widget is nil!")
    return
  end
  local JumpID = 0
  if 1 == Index then
    Widget.Text_GetMethod_1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1040000024))
    Widget.Text_GetMethod_2:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1040000024))
    JumpID = 13404
  end
  local isUnLocked = _SP.SystemFunctionController:IsSystemJumpUnlock(JumpID)
  if isUnLocked then
    Widget.Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Locked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind[Index])
    self.TabClickBind[Index] = nil
  end
  self.TabClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnTabClick, Index, JumpID, isUnLocked)
end

function c_UMG_Scenario_AffinityUI_Proccess:OnTabClick(DelegateID, Index, JumpID, isUnLocked)
  if not isUnLocked then
    local popup = self:GetOtherSubModule("Popup")
    if popup then
      popup:ShowToastWidgetByID(1010700122)
    else
      _SP.Logger.LogWarn("c_UMG_Scenario_AffinityUI_Proccess:OnTabClick \230\137\190\228\184\141\229\136\176Popup\230\168\161\229\157\151")
    end
    return
  end
  _SP.SystemFunctionController:ExecuteSystemJump(JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function c_UMG_Scenario_AffinityUI_Proccess:_OnRequestAffinityChanged(bSuccess, bHasPreferGift, bHasReturnGift, ReturnItems, ErrorCode)
  if not self._PreviewUIAffinityProgressData then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_OnRequestAffinityChanged self._PreviewUIAffinityProgressData is nil!")
    return
  end
  if not self._CurrentUIAffinityProgressData then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_OnRequestAffinityChanged self._CurrentUIAffinityProgressData is nil!")
    return
  end
  if not self._PreviewUIAffinityProgressData.Level or not self._CurrentUIAffinityProgressData.Level then
    return
  end
  if self._PreviewUIAffinityProgressData.Level > self._CurrentUIAffinityProgressData.Level then
    local Args = {
      WidgetBP = self.WidgetBP.DialogueMessag_Item.Schedule_Item_V2,
      AnimationName = "Up_In",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward,
        RestoreState = false
      }
    }
    self:PlayUserWidgetAnimation(Args)
  end
  self:OnAffinityDataInit()
  if bHasReturnGift then
    self:OnHasReturnGift()
  else
    self:OnNoReturnGift()
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:OnAffinityDataChanged()
  self._PreviewUIAffinityProgressData = self._SendGiftUISystem:GetPreviewUIAffinityProgressData(self._GiftItemListSelected)
  if not self._PreviewUIAffinityProgressData then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:OnAffinityDataChanged Getself._PreviewUIAffinityProgressData nil!")
    return
  end
  if 0 ~= self._CurrentUIAffinityProgressData.BreakTaskID and self._CurrentUIAffinityProgressData.bNeedFinishTask or self._CurrentUIAffinityProgressData.bMaxLevel then
    return
  end
  if 0 ~= #self._GiftItemListSelected and not self._PreviewUIAffinityProgressData.bValid then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:OnAffinityDataChanged self._PreviewUIAffinityProgressData is nil!")
  end
  if self._PreviewUIAffinityProgressData.Level > self._CurrentUIAffinityProgressData.Level then
    self:SetWidgetLuaBindingValue("DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_Text", tostring(self._PreviewUIAffinityProgressData.Level))
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if self._PreviewUIAffinityProgressData.bMaxLevel then
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = 1
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SBar_DeepBg_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    elseif 0 ~= self._PreviewUIAffinityProgressData.Progress then
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SBar_DeepBg_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = self._PreviewUIAffinityProgressData.Progress
    else
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = 1
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SBar_DeepBg_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
  else
    self:SetWidgetLuaBindingValue("DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Number_Text", tostring(self._CurrentUIAffinityProgressData.Level))
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Grade_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_Title_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Percent = self._PreviewUIAffinityProgressData.Progress
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SBar_DeepBg_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_PB_Affinity_Now_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  if self._PreviewUIAffinityProgressData.ExpAddition > 0 then
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Text = string.format("+%d", self._PreviewUIAffinityProgressData.ExpAddition)
  else
    self.WidgetBinding.DialogueMessag_Item_Schedule_Item_V2_SPTextBlock_UpNumber_Visibility = UE.ESlateVisibility.Collapsed
  end
  if not (self._PreviewUIAffinityProgressData.ExpAddition > 0 and (self._PreviewUIAffinityProgressData.bMaxLevel or 0 ~= self._CurrentUIAffinityProgressData.BreakTaskID and self._PreviewUIAffinityProgressData.bNeedFinishTask)) or 0 == self._CurrentUIAffinityProgressData.BreakTaskID or self._PreviewUIAffinityProgressData.bNeedFinishTask then
  else
  end
  goto lbl_230
  ::lbl_230::
  if not (self._PreviewUIAffinityProgressData.ExpAddition > 0) or 0 == self._CurrentUIAffinityProgressData.BreakTaskID or self._PreviewUIAffinityProgressData.bNeedFinishTask then
  else
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:OnShow()
end

function c_UMG_Scenario_AffinityUI_Proccess:_GoodMoodTextInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_GoodMoodTextInitialized Widget is nil Index: %d", Index)
    return
  end
  local NPCGoodMoodTrans = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_NPCGoodMood)
  local NPCGoodMoodStr = UE.USPFunctionLibrary.FormatText_CPP(NPCGoodMoodTrans, self._CharacterName)
  Widget.SPTextBlock_Describe:SetText(NPCGoodMoodStr)
end

function c_UMG_Scenario_AffinityUI_Proccess:_ThreeGiftTextInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_ThreeGiftTextInitialized Widget is nil Index: %d", Index)
    return
  end
  if 1 == Index then
    local NPCCanReceiveTrans = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_NPCCanReceive)
    local NPCCanReceiveStr = UE.USPFunctionLibrary.FormatText_CPP(NPCCanReceiveTrans, self._CharacterName, self._SendGiftUISystem:GetCharacterRemainingSendGiftTimes() + self._SendGiftUISystem:GetCharacterRemainingExtraGiftTimes())
    Widget.SPTextBlock_Describe:SetText(NPCCanReceiveStr)
  elseif 2 == Index then
    local PlayerCanGivingTrans = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_PlayerCanGiving)
    local PlayerCanGivingStr = UE.USPFunctionLibrary.FormatText_CPP(PlayerCanGivingTrans, self._RemainingGiftTimes)
    Widget.SPTextBlock_Describe:SetText(PlayerCanGivingStr)
  elseif 3 == Index then
    local NPCCanExtraReceiveTrans = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_NPCCanExtraReceive)
    local NPCCanExtraReceiveStr = UE.USPFunctionLibrary.FormatText_CPP(NPCCanExtraReceiveTrans, self._CharacterName, self._CharacterRemainingExtraGiftTimes)
    Widget.SPTextBlock_Describe:SetText(NPCCanExtraReceiveStr)
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:_TwoGiftTextInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_TwoGiftTextInitialized Widget is nil Index: %d", Index)
    return
  end
  if 1 == Index then
    local NPCCanReceiveTrans = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_NPCCanReceive)
    local NPCCanReceiveStr = UE.USPFunctionLibrary.FormatText_CPP(NPCCanReceiveTrans, self._CharacterName, self._SendGiftUISystem:GetCharacterRemainingSendGiftTimes() + self._SendGiftUISystem:GetCharacterRemainingExtraGiftTimes())
    Widget.SPTextBlock_Describe:SetText(NPCCanReceiveStr)
  elseif 2 == Index then
    local PlayerCanGivingTrans = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_PlayerCanGiving)
    local PlayerCanGivingStr = UE.USPFunctionLibrary.FormatText_CPP(PlayerCanGivingTrans, self._RemainingGiftTimes)
    Widget.SPTextBlock_Describe:SetText(PlayerCanGivingStr)
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:ReduceFunc(DeleID, Index, ItemData)
  if not self._BtnCountSelected or self._BtnCountSelected[Index] == nil then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:ReduceFunc _BtnCountSelected is nil Index: %d", tostring(Index))
    return
  end
  if self._BtnCountSelected[Index] <= 0 then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:ReduceFunc self._BtnCountSelected[Index] is nil Index: %d", tostring(Index))
    return
  end
  local Widget = self.WidgetBP.UniFallView_AwardItem:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:ReduceFunc not Widget Index: %d", tostring(Index))
    return
  end
  self._BtnCountSelected[Index] = self._BtnCountSelected[Index] - 1
  self:_TotalGiftGivingCountChange(false)
  if 0 == self._BtnCountSelected[Index] then
    Widget.ItemContent.Txt_Num:SetText(string.format("%d", ItemData.item_num))
    self._BtnStateSelected[Index] = false
    Widget:WBPSetSelect(false)
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    if ItemData.ItemID == self.CurSelectItemID then
      local Args = {
        WidgetBP = self.WidgetBP.RewardNotice_Item,
        AnimationName = "Common_Out",
        AnimationParams = {
          PlayMode = UE.EUMGSequencePlayMode.Forward,
          RestoreState = false
        }
      }
      self:PlayUserWidgetAnimation(Args)
      self.CurSelectItemID = nil
    end
  else
    Widget.ItemContent.Txt_Num:SetText(string.format("%d/%d", self._BtnCountSelected[Index], ItemData.item_num))
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:_SetRewardNoticeDescription(ItemData)
  local desc_params = ItemData.DescParams
  if type(desc_params) == "string" and "" ~= desc_params then
    desc_params = _SP.SPUtil.split(desc_params, "#", true)
  end
  if type(desc_params) == "table" and #desc_params > 0 then
    self:SetWidgetLuaBindingLocalizedText("RewardNotice_Item_SPTextBlock_Tips_Text", ItemData.Desc, nil, table.unpack(desc_params))
  else
    self:SetWidgetLuaBindingLocalizedText("RewardNotice_Item_SPTextBlock_Tips_Text", ItemData.Desc)
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:_OnOpepartionPromptInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_OnOpepartionPromptInitialized Widgetis nil Index: %d", Index)
    return
  end
  if not self._BagGiftItemList[Index] then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_OnOpepartionPromptInitialized Index not in self._BagGiftItemList,  Index: %d", Index)
    return
  end
  _SP.UIManager:SetNavigationContextId(Widget, 7, false)
  local ItemData = self._BagGiftItemList[Index]
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemData.ItemID, ItemData.item_num, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Equip, true)
  if self._PreferGiftsData[ItemData.ItemID] then
    Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_Marked:SetActiveByTag("FavorabilityLove")
  else
    Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local CanSendGift = self._AffinityModule:CanSendGiftToCharacter(self._SendGiftUISystem:GetCurrentCharacterID(), ItemData.ItemID)
  if CanSendGift then
    Widget.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_State:SetActiveByTag("Ban")
  end
  Widget:WBPSetDisable(not CanSendGift)
  if self._GiftBtnClickHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._GiftBtnClickHandle[Index])
  end
  if self._GiftBtnClickHandleOnGamepad[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._GiftBtnClickHandleOnGamepad[Index])
  end
  if CanSendGift and self._BtnCountSelected and self._BtnCountSelected[Index] and self._BtnCountSelected[Index] > 0 then
    Widget.ItemContent.Txt_Num:SetText(string.format("%d/%d", self._BtnCountSelected[Index], ItemData.item_num))
    Widget:WBPSetSelect(true)
    Widget.Slot_Reduce:SetActiveByTag("Reduce")
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local ReduceItemWidget = Widget.Slot_Reduce:GetActiveChildWidget()
    self._GiftBtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ReduceItemWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.ReduceFunc, Index, ItemData)
    self._GiftBtnClickHandleOnGamepad[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slot_Reduce_Btn_ClickArea.OnClicked, self, self.ReduceFunc, Index, ItemData)
  else
    Widget:WBPSetSelect(false)
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self._BtnClickHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._BtnClickHandle[Index])
  end
  if self._BtnGamepadClickHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._BtnGamepadClickHandle[Index])
  end
  self._BtnGamepadClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ShowTipsBtn.OnClicked, self, function()
    if not CanSendGift then
      return
    end
    self.WidgetBinding.RewardNotice_Item_Image_Icon_Visibility = UE.ESlateVisibility.Collapsed
    self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadItemIcon)
    self:SetWidgetLuaBindingLocalizedText("RewardNotice_Item_SPTextBlock_Title_Text", ItemData.Name)
    self:_SetRewardNoticeDescription(ItemData)
    self.WidgetBinding.RewardNotice_Item_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if ItemData.ItemID ~= self.CurSelectItemID then
      local Args = {
        WidgetBP = self.WidgetBP.RewardNotice_Item,
        AnimationName = "Common_In",
        AnimationParams = {
          PlayMode = UE.EUMGSequencePlayMode.Forward,
          RestoreState = false
        }
      }
      self:PlayUserWidgetAnimation(Args)
      local ItemRare = self:_GetItemRare(ItemData.ItemID)
      if ItemRare and self.WidgetBP.RewardNotice_ItemQualityColor[ItemRare] then
        self.WidgetBinding.RewardNotice_Item_Image_Quality_ColorAndOpacity = self.WidgetBP.RewardNotice_ItemQualityColor[ItemRare]
      else
        _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:ShowRewardNoticeItem ItemRare or self.WidgetBP.RewardNotice_ItemQualityColor[ItemRare] is nil! ItemRare: %s", tostring(ItemRare))
      end
    end
    self.CurSelectItemID = ItemData.ItemID
  end)
  self._BtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
    if not CanSendGift then
      return
    end
    local CharacterActualRemainingTimes = self._SendGiftUISystem:GetEffectiveRemainingGiftTimes()
    if CharacterActualRemainingTimes < self._TotalGiftGivingCount + 1 then
      local popup_module = self:GetOtherSubModule("Popup")
      if nil ~= popup_module then
        if self._SendGiftUISystem:GetCharacterRemainingSendGiftTimes() <= self._RemainingGiftTimes then
          popup_module:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.ViewText_GiftGivingCountNotEnough, nil, self._CharacterName)
        else
          popup_module:ShowToastWidgetByID(1951000184)
        end
      end
      return
    end
    
    local function ConfirmFunc()
      local OldValue = self._BtnStateSelected[Index]
      if OldValue then
        local OldNum = self._BtnCountSelected[Index] or 0
        if self._PlayerDetailDataModule:GetItemCount(ItemData.ItemID) < OldNum + 1 then
          return
        end
        self._BtnCountSelected[Index] = OldNum + 1
        self:_TotalGiftGivingCountChange(true)
        Widget.ItemContent.Txt_Num:SetText(string.format("%d/%d", self._BtnCountSelected[Index], ItemData.item_num))
      else
        self._BtnCountSelected[Index] = 1
        self._BtnStateSelected[Index] = true
        self:_TotalGiftGivingCountChange(true)
        Widget.ItemContent.Txt_Num:SetText(string.format("%d/%d", self._BtnCountSelected[Index], ItemData.item_num))
        Widget:WBPSetSelect(true)
        Widget.Slot_Reduce:SetActiveByTag("Reduce")
        Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        local ReduceItemWidget = Widget.Slot_Reduce:GetActiveChildWidget()
        if self._GiftBtnClickHandle[Index] then
          _SP.DelegateEntry:UnRegisterCppDelegate(self._GiftBtnClickHandle[Index])
        end
        if self._GiftBtnClickHandleOnGamepad[Index] then
          _SP.DelegateEntry:UnRegisterCppDelegate(self._GiftBtnClickHandleOnGamepad[Index])
        end
        self._GiftBtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ReduceItemWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.ReduceFunc, Index, ItemData)
        self._GiftBtnClickHandleOnGamepad[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slot_Reduce_Btn_ClickArea.OnClicked, self, self.ReduceFunc, Index, ItemData)
      end
      self.WidgetBinding.RewardNotice_Item_Image_Icon_Visibility = UE.ESlateVisibility.Collapsed
      self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadItemIcon)
      self:SetWidgetLuaBindingLocalizedText("RewardNotice_Item_SPTextBlock_Title_Text", ItemData.Name)
      self:_SetRewardNoticeDescription(ItemData)
      self.WidgetBinding.RewardNotice_Item_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      if ItemData.ItemID ~= self.CurSelectItemID then
        local Args = {
          WidgetBP = self.WidgetBP.RewardNotice_Item,
          AnimationName = "Common_In",
          AnimationParams = {
            PlayMode = UE.EUMGSequencePlayMode.Forward,
            RestoreState = false
          }
        }
        self:PlayUserWidgetAnimation(Args)
        local ItemRare = self:_GetItemRare(ItemData.ItemID)
        if ItemRare and self.WidgetBP.RewardNotice_ItemQualityColor[ItemRare] then
          self.WidgetBinding.RewardNotice_Item_Image_Quality_ColorAndOpacity = self.WidgetBP.RewardNotice_ItemQualityColor[ItemRare]
        else
          _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:ShowRewardNoticeItem ItemRare or self.WidgetBP.RewardNotice_ItemQualityColor[ItemRare] is nil! ItemRare: %s", tostring(ItemRare))
        end
      end
      self.CurSelectItemID = ItemData.ItemID
    end
    
    local function CancelFunc()
    end
    
    local TempGiftItemListSelected = _SP.DeepCopyTable(self._GiftItemListSelected, {})
    if TempGiftItemListSelected[Index] then
      TempGiftItemListSelected[Index].ItemCount = TempGiftItemListSelected[Index].ItemCount + 1
    else
      TempGiftItemListSelected[Index] = {
        ItemID = ItemData.ItemID,
        ItemCount = 1
      }
    end
    local TempPreviewUIAffinityProgressData = self._SendGiftUISystem:GetPreviewUIAffinityProgressData(TempGiftItemListSelected)
    if 0 ~= self._CurrentUIAffinityProgressData.BreakTaskID and self._CurrentUIAffinityProgressData.bNeedFinishTask then
      local popup_module = self:GetOtherSubModule("Popup")
      if nil ~= popup_module then
        popup_module:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.ViewText_NeedFinishTaskLimit)
      end
      return
    end
    if not self._CurrentUIAffinityProgressData.bMaxLevel and TempPreviewUIAffinityProgressData.bLostExp then
      if self:GetOtherSubModule("Popup") then
        local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
        local args = {}
        args.title = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_MessageTitle)
        args.content = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_MessageContent)
        args.confirmCallBack = ConfirmFunc
        args.cancelCallBack = CancelFunc
        args.luaObject = self
        if popup then
          popup:OnOpenDialog(args)
        else
          _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_OnOpepartionPromptInitialized PopupSystem is nil!")
        end
      else
        _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_OnOpepartionPromptInitialized popup_module is nil!")
      end
    else
      ConfirmFunc()
    end
  end)
end

function c_UMG_Scenario_AffinityUI_Proccess:OnLoadItemIcon(Texture)
  if not Texture then
    return
  end
  self.WidgetBinding.RewardNotice_Item_Image_Icon_SetBrushFromTexture = Texture
  self.WidgetBinding.RewardNotice_Item_Image_Icon_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_Scenario_AffinityUI_Proccess:OnLoadItemQualityIcon(Texture)
  if not Texture then
    return
  end
  self.WidgetBinding.RewardNotice_Item_Image_Quality_SetBrushFromTexture = Texture
  self.WidgetBinding.RewardNotice_Item_Image_Quality_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_Scenario_AffinityUI_Proccess:_TotalGiftGivingCountChange(BAddCount)
  if BAddCount then
    self._TotalGiftGivingCount = self._TotalGiftGivingCount + 1
    if 1 == self._TotalGiftGivingCount then
      self.WidgetBinding.SPTextBlock_RewardHint_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.HorizontalBox_Btn_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      local Args = {
        WidgetBP = self.WidgetBP,
        AnimationName = "Btn_Switch",
        AnimationParams = {
          PlayMode = UE.EUMGSequencePlayMode.Forward,
          RestoreState = false
        }
      }
      self:PlayUserWidgetAnimation(Args)
    end
  else
    self._TotalGiftGivingCount = math.max(self._TotalGiftGivingCount - 1, 0)
    if 0 == self._TotalGiftGivingCount then
      self.WidgetBinding.SPTextBlock_RewardHint_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.HorizontalBox_Btn_Visibility = UE.ESlateVisibility.Collapsed
      local Args = {
        WidgetBP = self.WidgetBP,
        AnimationName = "Btn_Switch",
        AnimationParams = {
          PlayMode = UE.EUMGSequencePlayMode.Reverse,
          RestoreState = false
        }
      }
      self:PlayUserWidgetAnimation(Args)
    end
  end
  self._GiftItemListSelected = {}
  for Index, Count in pairs(self._BtnCountSelected) do
    if Count > 0 then
      local ItemData = self._BagGiftItemList[Index]
      if ItemData then
        self._GiftItemListSelected[Index] = {
          ItemID = ItemData.ItemID,
          ItemCount = Count
        }
      else
        _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_TotalGiftGivingCountChange Index Error!")
      end
    end
  end
  self:OnAffinityDataChanged()
end

function c_UMG_Scenario_AffinityUI_Proccess:OnHidden()
  self:_UnregisterInviteGiftController()
  self._TotalGiftGivingCount = 0
  self._PreferGiftsData = {}
  self.CurSelectItemID = nil
  for k, v in pairs(self._BtnCountSelected) do
    self._BtnCountSelected[k] = 0
  end
  for k, v in pairs(self._BtnStateSelected) do
    self._BtnStateSelected[k] = false
  end
  self:OnUnBindEvent()
  self.BShowUpgradeAnim = false
  self.BFirstThanLevelProcess = false
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
  for k, v in pairs(self.TabClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind = {}
  if self.CommonTop then
    self.CommonTop:UnBindCloseBtnClick()
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Scenario_AffinityUI_Proccess:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()")
  self:OnSkipGiftClicked()
end

function c_UMG_Scenario_AffinityUI_Proccess:BindEvent_RewardNotice_Item_UMG_Common_Btn_Information_ButtonClickedEvent()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Scenario_AffinityUI_Proccess:BindEvent_RewardNotice_Item_UMG_Common_Btn_Information_ButtonClickedEvent : Popup is nil")
    return
  end
  if not self.CurSelectItemID then
    _SP.Logger.Log("c_UMG_Scenario_AffinityUI_Proccess:BindEvent_RewardNotice_Item_UMG_Common_Btn_Information_ButtonClickedEvent : self.CurSelectItemID is nil")
    return
  end
  local itemList = {}
  itemList[#itemList + 1] = self.CurSelectItemID
  local args = {
    ItemListIds = itemList,
    CurClickIndex = 1,
    isShowJumpLocked = true
  }
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    Controller:SwitchGroupBySystemLogic("CommonPropsTips", args, "CommonPropsTips")
  else
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:BindEvent_RewardNotice_Item_UMG_Common_Btn_Information_ButtonClickedEvent SystemFunctionController is nil!")
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:BindEvent_UMG_Common_Btn_Primary_Dark_ButtonClickedEvent()
  if not self._BagGiftItemList then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:BindEvent_UMG_Common_Btn_Primary_Dark_ButtonClickedEvent BagGiftItemList nil!")
    return
  end
  self.WidgetBP.UniFallView_AwardItem:BP_ResetItems(#self._BagGiftItemList)
  for k, v in pairs(self._BtnStateSelected) do
    self._BtnStateSelected[k] = false
  end
  for k, v in pairs(self._BtnCountSelected) do
    self._BtnCountSelected[k] = 0
  end
  self._GiftItemListSelected = {}
  self._TotalGiftGivingCount = 0
  self.WidgetBinding.SPTextBlock_RewardHint_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HorizontalBox_Btn_Visibility = UE.ESlateVisibility.Collapsed
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Btn_Switch",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Reverse,
      RestoreState = false
    }
  }
  self:PlayUserWidgetAnimation(Args)
  self.CurSelectItemID = nil
  local Args2 = {
    WidgetBP = self.WidgetBP.RewardNotice_Item,
    AnimationName = "Common_Out",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false
    }
  }
  self:PlayUserWidgetAnimation(Args2)
  local Args = {
    WidgetBP = self.WidgetBP.DialogueMessag_Item.Schedule_Item_V2,
    AnimationName = "Title_Switch",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Reverse,
      RestoreState = false
    }
  }
  self:PlayUserWidgetAnimation(Args)
  self:OnAffinityDataInit()
end

function c_UMG_Scenario_AffinityUI_Proccess:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent()
  if 0 ~= self._CurrentUIAffinityProgressData.BreakTaskID and self._CurrentUIAffinityProgressData.bNeedFinishTask then
    local popup_module = self:GetOtherSubModule("Popup")
    if nil ~= popup_module then
      popup_module:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.ViewText_NeedFinishTaskLimit)
    end
    return
  end
  if self._CurrentUIAffinityProgressData.bMaxLevel then
    if self:GetOtherSubModule("Popup") then
      local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
      local args = {}
      args.title = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_MessageTitle)
      args.content = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ViewText_MaxLevelLimit)
      args.confirmCallBack = self._SendGift
      args.cancelCallBack = self._Cancel
      args.luaObject = self
      if popup then
        popup:OnOpenDialog(args)
      else
        _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent PopupSystem is nil!")
      end
    else
      _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent popup_module is nil!")
    end
  else
    self:_SendGift()
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:_SendGift()
  if self.InviteModule then
    self.InviteModule:ReqSendInviteGift(self._GiftItemListSelected)
    self:BindEvent_UMG_Common_Btn_Primary_Dark_ButtonClickedEvent()
  else
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent InviteModule is nil!")
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:_Cancel()
end

function c_UMG_Scenario_AffinityUI_Proccess:ClearData()
  if not self._BagGiftItemList then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:ClearData BagGiftItemList nil!")
    return
  end
  self.WidgetBP.UniFallView_AwardItem:BP_ResetItems(#self._BagGiftItemList)
  for k, v in pairs(self._BtnStateSelected) do
    self._BtnStateSelected[k] = false
  end
  for k, v in pairs(self._BtnCountSelected) do
    self._BtnCountSelected[k] = 0
  end
  self._GiftItemListSelected = {}
  self._TotalGiftGivingCount = 0
  self.WidgetBinding.SPTextBlock_RewardHint_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HorizontalBox_Btn_Visibility = UE.ESlateVisibility.Collapsed
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Btn_Switch",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Reverse,
      RestoreState = false
    }
  }
  self:PlayUserWidgetAnimation(Args)
  self.CurSelectItemID = nil
  local Args = {
    WidgetBP = self.WidgetBP.DialogueMessag_Item.Schedule_Item_V2,
    AnimationName = "Title_Switch",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Reverse,
      RestoreState = false
    }
  }
  self:PlayUserWidgetAnimation(Args)
  self:OnAffinityDataInit()
end

function c_UMG_Scenario_AffinityUI_Proccess:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_Scenario_AffinityUI_Proccess:_OnInputDeviceChanged(DeviceType)
  self.DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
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

function c_UMG_Scenario_AffinityUI_Proccess:_GetItemRare(ItemID)
  local P_ItemTable_Row_Data = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemID)
  if P_ItemTable_Row_Data and P_ItemTable_Row_Data.Rare then
    return P_ItemTable_Row_Data.Rare
  end
  _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_GetItemRare P_ItemTable_Row_Data or P_ItemTable_Row_Data.Rare is nil! ItemID: %s", tostring(ItemID))
  return _SP.DataManager.DataEnumTypeConfig.ItemRare.White
end

function c_UMG_Scenario_AffinityUI_Proccess:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo("AffinityGift")
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:_OnOpepartionPromptInitialized2(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:_OnOpepartionPromptInitialized2 Widgetis nil Index: %s", Index)
    return
  end
  if self._DialogueBtnHoverHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._DialogueBtnHoverHandle[Index])
  end
  self._DialogueBtnHoverHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnHovered, self, function()
    if self.CurSelectedIndex ~= Index then
      self.CurSelectedIndex = Index
      self:ProcessAnimItem()
    end
  end)
  Widget.Txt_scroll:SetText("")
  Widget.Image_Icon:SetBrushFromTexture(self.WidgetBP.DialogueIcon[Index])
  if self._DialogueBtnClickHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._DialogueBtnClickHandle[Index])
  end
  if 1 == Index then
    Widget.TextBlock_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000191))
    self._DialogueBtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, function()
      self:OnSkipGiftClicked()
    end)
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

function c_UMG_Scenario_AffinityUI_Proccess:_OnOpepartionPromptReleased2(DelegateID, Index, Widget)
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

function c_UMG_Scenario_AffinityUI_Proccess:InitIndex()
  self.CurSelectedIndex = 1
  self.LastSelectedIndex = 1
  self:AnimItemIn(self.CurSelectedIndex)
end

function c_UMG_Scenario_AffinityUI_Proccess:IndexUp()
  if self.LastSelectedIndex <= 1 then
    self.CurSelectedIndex = self.ItemBum
  else
    self.CurSelectedIndex = self.CurSelectedIndex - 1
  end
  self:ProcessAnimItem()
end

function c_UMG_Scenario_AffinityUI_Proccess:IndexDown()
  if self.LastSelectedIndex >= self.ItemBum then
    self.CurSelectedIndex = 1
  else
    self.CurSelectedIndex = self.CurSelectedIndex + 1
  end
  self:ProcessAnimItem()
end

function c_UMG_Scenario_AffinityUI_Proccess:IndexClick()
  if 1 ~= self.DeviceType or not self.CurSelectedIndex then
    return
  end
  local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.CurSelectedIndex - 1)
  if Widget and Widget.Button_Item and Widget.Button_Item.OnClicked and Widget.Button_Item.OnClicked.Broadcast then
    Widget.Button_Item.OnClicked:Broadcast()
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:ProcessAnimItem()
  _SP.Logger.LogWithGFrameNumber("[DialogueUI]c_UMG_Scenario_AffinityUI_Proccess:ProcessAnimItem self.CurSelectedIndex: %s self.LastSelectedIndex: %s", tostring(self.CurSelectedIndex), tostring(self.LastSelectedIndex))
  if self.CurSelectedIndex and self.LastSelectedIndex then
    self:AnimItemIn(self.CurSelectedIndex)
    self:AnimItemOut(self.LastSelectedIndex)
    self.LastSelectedIndex = self.CurSelectedIndex
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:AnimItemIn(Index)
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

function c_UMG_Scenario_AffinityUI_Proccess:AnimItemOut(Index)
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

function c_UMG_Scenario_AffinityUI_Proccess:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_Scenario_AffinityUI_Proccess:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      self:OnExitKeyExecute()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
      self:IndexClick()
      return true
    end
  end
  return false
end

function c_UMG_Scenario_AffinityUI_Proccess:_RefreshGiftAvailability()
  local bCanSendGift = self.GiftState and self.GiftState.bCanSendGift == true
  self:_SetGiftAvailabilityVisible(bCanSendGift)
end

function c_UMG_Scenario_AffinityUI_Proccess:_SetGiftAvailabilityVisible(bCanSendGift)
  if bCanSendGift then
    self.WidgetBP.UniFallView_Interacting:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CanvasPanel_Award:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.HorizontalBox_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.HB_AffinityUp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.HB_GiftTips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Panel_GiftCount:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.DialogueMessag_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.CanvasPanel_0:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.UniFallView_Interacting:SetVisibility(UE.ESlateVisibility.Visible)
    self.WidgetBP.CanvasPanel_Award:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.HB_AffinityUp:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.HB_GiftTips:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Panel_GiftCount:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.UniFallView_Interacting:BP_ResetItems(1)
    self.WidgetBP.DialogueMessag_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CanvasPanel_0:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:_PlayGiftAvailabilityScenario()
  if not self.GiftState or not self.InviteSessionID then
    return false
  end
  if self.GiftState.bCanSendGift then
    return false
  end
  local ScenarioKeyByReason = {
    PlayerLimit = "InvitePlayerLimitScenarioID",
    CharacterLimit = "InviteCharacterLimitScenarioID",
    NoGift = "InviteNoGiftScenarioID"
  }
  local ScenarioKey = ScenarioKeyByReason[self.GiftState.Reason]
  if not ScenarioKey then
    _SP.Logger.LogError("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_PlayGiftAvailabilityScenario unknown reason:%s", tostring(self.GiftState.Reason))
    return false
  end
  local ConstConfigType = _SP.DataManager.DBConfig.TableType.C_AffinityConstConfig
  local ScenarioID = ConstConfigType and tonumber(_SP.DataManager:GetTablePairValue(ConstConfigType, ScenarioKey)) or 0
  if not ScenarioID or ScenarioID <= 0 then
    _SP.Logger.LogError("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_PlayGiftAvailabilityScenario missing config key:%s", ScenarioKey)
    return false
  end
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  local ScenarioType = ScenarioSys and ScenarioSys:GetScenarioType(ScenarioID)
  if not ScenarioSys or ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    _SP.Logger.LogError("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_PlayGiftAvailabilityScenario scenario must be F type ScenarioID:%d type:%s", ScenarioID, tostring(ScenarioType))
    return false
  end
  local Params = ScenarioSys:GetPlayerParams()
  Params.ScenarioInstanceIDs = {ScenarioID}
  Params.PlayReason = "AffinityInviteGiftAvailability"
  _SP.Logger.LogFormat("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_PlayGiftAvailabilityScenario play scenario:%s key:%s session:%s", tostring(ScenarioID), ScenarioKey, tostring(self.InviteSessionID))
  ScenarioSys:LightWeightPlay(Params)
  return true
end

function c_UMG_Scenario_AffinityUI_Proccess:OnSkipGiftClicked()
  return self:_SubmitScenarioNode(self.OpenData and self.OpenData.SkipIndex, "SkipButton")
end

function c_UMG_Scenario_AffinityUI_Proccess:OnHasReturnGift()
  return self:_SubmitScenarioNode(self.OpenData and self.OpenData.ReturnGiftIndex, "OnHasReturnGift")
end

function c_UMG_Scenario_AffinityUI_Proccess:OnNoReturnGift()
  return self:_SubmitScenarioNode(self.OpenData and self.OpenData.NormalGitfIndex, "OnNoReturnGift")
end

function c_UMG_Scenario_AffinityUI_Proccess:_SubmitScenarioNode(NodeID, Source)
  NodeID = tonumber(NodeID)
  if not (self.OpenData and self.InviteSessionID and not self.bBranchSubmitted and NodeID) or NodeID <= 0 then
    _SP.Logger.LogWarn("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_SubmitScenarioNode invalid state source:%s node:%s", tostring(Source), tostring(NodeID))
    return false
  end
  local InviteContext = self.InviteModule and self.InviteModule:GetCurrentInviteContext()
  local InviteState = self.InviteModule and self.InviteModule.SubModuleConfig.AffinityInviteState
  if not (InviteContext and InviteState) or InviteContext.SessionID ~= self.InviteSessionID or InviteContext.InviteState ~= InviteState.PlayingScenario then
    _SP.Logger.LogWarn("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_SubmitScenarioNode invite session changed source:%s", tostring(Source))
    return false
  end
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
  local ScenarioPlayer = ScenarioSys and self.ScenarioInstanceID and ScenarioSys.Players and ScenarioSys.Players[self.ScenarioInstanceID]
  local OptionNodes = ScenarioPlayer and ScenarioPlayer.OptionNodes
  if not (ScenarioSys and ScenarioPlayer) or type(OptionNodes) ~= "table" then
    _SP.Logger.LogError("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_SubmitScenarioNode scenario player/options unavailable node:%s scenarioInstance:%s session:%s", tostring(NodeID), tostring(self.ScenarioInstanceID), tostring(self.InviteSessionID))
    return false
  end
  local OptionIndex
  for Index, OptionNodeID in pairs(OptionNodes) do
    if tonumber(Index) == NodeID and tonumber(Index) then
      OptionIndex = tonumber(Index)
      break
    end
  end
  if not OptionIndex then
    _SP.Logger.LogWarn("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_SubmitScenarioNode target node is not a current option source:%s node:%s scenarioInstance:%s session:%s", tostring(Source), tostring(NodeID), tostring(self.ScenarioInstanceID), tostring(self.InviteSessionID))
    return false
  end
  self.bBranchSubmitted = true
  local bSelected = ScenarioSys:SelectCurrentScenarioOption(OptionIndex, self.ScenarioInstanceID)
  if not bSelected then
    self.bBranchSubmitted = false
    _SP.Logger.LogWarn("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_SubmitScenarioNode option selection failed source:%s node:%s optionIndex:%s scenarioInstance:%s session:%s", tostring(Source), tostring(NodeID), tostring(OptionIndex), tostring(self.ScenarioInstanceID), tostring(self.InviteSessionID))
    return false
  end
  _SP.Logger.LogFormat("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:_SubmitScenarioNode submitted source:%s node:%s optionIndex:%s scenarioInstance:%s session:%s", tostring(Source), tostring(NodeID), tostring(OptionIndex), tostring(self.ScenarioInstanceID), tostring(self.InviteSessionID))
  self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
  return true
end

function c_UMG_Scenario_AffinityUI_Proccess:_UnregisterInviteGiftController()
  if self.InviteModule and self.InviteSessionID then
    self.InviteModule:UnregisterGiftController(self, self.InviteSessionID)
  end
  self.InviteSessionID = nil
  self.ScenarioInstanceID = nil
end

function c_UMG_Scenario_AffinityUI_Proccess:GM_AdvanceGiftBranch(BranchName)
  if not (self.OpenData and self.InviteSessionID) or self.bBranchSubmitted then
    _SP.Logger.LogWarn("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:GM_AdvanceGiftBranch UI inactive or branch already submitted")
    return false
  end
  local BranchNodeField = {
    Skip = "SkipIndex",
    NormalGift = "NormalGitfIndex",
    ReturnGift = "ReturnGiftIndex"
  }
  local NodeField = BranchNodeField[BranchName]
  local NodeID = NodeField and tonumber(self.OpenData[NodeField]) or nil
  if not NodeID or NodeID <= 0 then
    _SP.Logger.LogWarn("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:GM_AdvanceGiftBranch missing node branch:%s", tostring(BranchName))
    return false
  end
  return self:_SubmitScenarioNode(NodeID, "GM_" .. BranchName)
end

function c_UMG_Scenario_AffinityUI_Proccess:OnOpenScenarioWidget(OpenData)
  self:AcquireDynamicSkipBlock()
  self.OpenData = OpenData or {}
  self.InviteSessionID = nil
  self.ScenarioInstanceID = nil
  self.bBranchSubmitted = false
  self.InviteModule = self.InviteModule or self:GetOtherSubModule("AffinityInvite")
  local InviteContext = self.InviteModule and self.InviteModule:GetCurrentInviteContext()
  local InviteState = self.InviteModule and self.InviteModule.SubModuleConfig.AffinityInviteState
  if InviteContext and InviteState and InviteContext.InviteState == InviteState.PlayingScenario then
    self.InviteSessionID = InviteContext.SessionID
    if not self.InviteModule:RegisterGiftController(self, self.InviteSessionID) then
      self.InviteSessionID = nil
    end
    self._SendGiftUISystem:SetCurrentCharacterUniqueID(InviteContext and InviteContext.CharacterUID or nil)
  end
  if self.InviteSessionID then
    local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
    local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
    local ScenarioPlayer = self.OpenData.Player or ScenarioSys and ScenarioSys.OnlyPlayingPlayer
    self.ScenarioInstanceID = ScenarioPlayer and ScenarioPlayer.ScenarioInstanceID or nil
    if not self.ScenarioInstanceID then
      _SP.Logger.LogError("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:OnOpenScenarioWidget main scenario instance unavailable session:%s", tostring(self.InviteSessionID))
    end
  end
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.InviteSessionID then
    self.GiftState = self.InviteModule:GetInviteGiftState()
    self:OnInitUIData()
    self:_RefreshGiftAvailability()
    _SP.Logger.LogFormat("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:OnOpenScenarioWidget session:%s scenarioInstance:%s canSendGift:%s reason:%s", tostring(self.InviteSessionID), tostring(self.ScenarioInstanceID), tostring(self.GiftState and self.GiftState.bCanSendGift), tostring(self.GiftState and self.GiftState.Reason))
    self:_PlayGiftAvailabilityScenario()
  else
    self.GiftState = nil
    self:_SetGiftAvailabilityVisible(false)
    _SP.Logger.LogError("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:OnOpenScenarioWidget invite session unavailable")
  end
  if not self.OnQTESkipHandle then
    self.OnQTESkipHandle = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterQTESkipEvent(self, self.OnQTESkip)
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:CloseScenarioWidget()
  _SP.Logger.LogFormat("[AffinityInvite] c_UMG_Scenario_AffinityUI_Proccess:CloseScenarioWidget session:%s", tostring(self.InviteSessionID))
  self:_UnregisterInviteGiftController()
  self:Destroy3DUI()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
  self:ReleaseDynamicSkipBlock()
end

function c_UMG_Scenario_AffinityUI_Proccess:AcquireDynamicSkipBlock()
  if self.DynamicSkipBlockActive then
    return
  end
  local ScenarioUISys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and ScenarioUISys.PushDynamicSkipBlock then
    ScenarioUISys:PushDynamicSkipBlock(self)
    self.DynamicSkipBlockActive = true
    _SP.Logger.Log("c_UMG_Scenario_AffinityUI_Proccess:AcquireDynamicSkipBlock")
  end
end

function c_UMG_Scenario_AffinityUI_Proccess:ReleaseDynamicSkipBlock()
  if not self.DynamicSkipBlockActive then
    return
  end
  local ScenarioUISys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and ScenarioUISys.PopDynamicSkipBlock then
    ScenarioUISys:PopDynamicSkipBlock(self)
  end
  self.DynamicSkipBlockActive = false
  _SP.Logger.Log("c_UMG_Scenario_AffinityUI_Proccess:ReleaseDynamicSkipBlock")
end

function c_UMG_Scenario_AffinityUI_Proccess:OnQTESkip()
  _SP.Logger.Log("c_UMG_Scenario_AffinityUI_Proccess:OnQTESkip")
  self:OnSkipGiftClicked()
end

function c_UMG_Scenario_AffinityUI_Proccess:OnInitUIData()
  _SP.Logger.Log("c_UMG_Scenario_AffinityUI_Proccess:OnInitUIData")
  self._PreferGiftsData = self._SendGiftUISystem:GetPreferGiftsData() or {}
  self._TotalGiftGivingCount = 0
  self._CharacterName = _SP.MultiLanguageManager:GetLanguageTransData(self._AffinityModule:GetAffinityCharacterName(self._SendGiftUISystem:GetCurrentCharacterID()))
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.ParentSubModule.SubModuleConfig.LocID.InfoText_GiftGiving)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Primary_Dark_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.BtnText_ClearChoose)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Primary_Light_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.BtnText_GiftGiving)
  self.WidgetBinding.HorizontalBox_Btn_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.RewardNotice_Item_Visibility = UE.ESlateVisibility.Collapsed
  self:OnBindEvent()
  self:OnAffinityDataInit()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 0, false)
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if TopInfoController then
    TopInfoController:SetFeatureKey("AffinityGift")
    TopInfoController:SetWidgetLuaBindingLocalizedText("Key_Console_WBPText", 1000001026)
  else
    _SP.Logger.LogError("c_UMG_Scenario_AffinityUI_Proccess:OnInitUIData TopInfoController is nil")
  end
  if self.CommonTop then
    self.CommonTop:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
end

return c_UMG_Scenario_AffinityUI_Proccess
