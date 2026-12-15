local c_UMG_CharacterConstellation_DetailsScream = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterConstellation_DetailsScream:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Currency_Cell_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Currency_Cell_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Info_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Info_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Info_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Info_CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Info_CharShow_IntroTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Info_UniFallView_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Info_Btn_Activate_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CharC_Info_Btn_Activate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Info_Btn_Activate_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Info_Btn_Activate_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CharC_Info_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharC_Info_Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Info_Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Info_CharShow_IntroTitle_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Info_Btn_Activate_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("CharC_Info_CharShow_IntroTitle_UMG_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("CharC_Info_Btn_Activate_Key_Console_WBPText", 1000001001)
  self.DataSystem = self.ParentSubModule.SubSystems.ConstellationData
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CostItemInfo = {}
  self.TabBtnClickedBind = {}
  self.ItemBtnClickedBind = {}
  self.IconLoadBind = {}
  self.RedDotRegisterIdMap = {}
end

function c_UMG_CharacterConstellation_DetailsScream:OnUnInitialize()
end

function c_UMG_CharacterConstellation_DetailsScream:OnShow()
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_CharacterConstellation_DetailsScream:OnShow PlayerDetailDataModule is nil")
    return
  end
  self.ActivatePerformTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.ActivatePerformTimer:Bind(self, self.SwitchActivatePerform, false)
  self.TabEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Tab.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
  self.ItemEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharC_Info.UniFallView_Item.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
  self.ConstellationActiveHandle = self.PlayerDetailDataModule:RegisterCharacterConstellationActive(self, self.OnConstellationActive)
  self.ConstellationInfoList = self.PlayerDetailDataModule:GetCharacterConstellationDisplayInfo(self.DataSystem:GetCurCharacterID())
  if not self.ConstellationInfoList then
    _SP.Logger.LogError("c_UMG_CharacterConstellation_DetailsScream:OnShow ConstellationInfoList is nil")
    return
  end
  self.WidgetBP.UniFallView_Tab:BP_SetListItems(#self.ConstellationInfoList)
  self.WidgetBP.UniFallView_Tab:BP_SetSelectedItem(self.DataSystem:GetSelectConstellationLevel() - 1)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CurCharacterData = self.DataSystem:GetCurCharacterData()
  self.SelectIndex = 0
  local trainingModule = self:GetTrainingModule()
  if trainingModule then
    trainingModule:JumpToConstellationPoint(0, self.DataSystem:GetSelectConstellationLevel())
    self.DataSystem:NotifyJumpToConstellation(self.DataSystem:GetSelectConstellationLevel())
  end
  self:InitText()
end

function c_UMG_CharacterConstellation_DetailsScream:OnExitKeyExecute()
  self.bExitFromKey = true
  self.DataSystem:SwitchConstellationDetailPanelState(false)
  return true
end

function c_UMG_CharacterConstellation_DetailsScream:OnHidden()
  self.WidgetBP.UniFallView_Tab:BP_ClearSelection()
  self:ReportClickAction(1)
  if self.TabEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabEntryInitializedHandle)
    self.TabEntryInitializedHandle = nil
  end
  if self.ItemEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemEntryInitializedHandle)
    self.ItemEntryInitializedHandle = nil
  end
  if self.ConstellationActiveHandle then
    self.PlayerDetailDataModule:UnRegisterCharacterConstellationActive(self.ConstellationActiveHandle)
    self.ConstellationActiveHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for key, value in pairs(self.TabBtnClickedBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.TabBtnClickedBind = {}
  for key, value in pairs(self.ItemBtnClickedBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ItemBtnClickedBind = {}
  for key, value in pairs(self.IconLoadBind) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(value)
  end
  self.IconLoadBind = {}
  if self.ActivatePerformTimer then
    self.ActivatePerformTimer:UnBind()
    self.ActivatePerformTimer = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  local training_module = self:GetTrainingModule()
  if nil ~= training_module and nil ~= training_module.RedDotUI then
    for _, register_id in pairs(self.RedDotRegisterIdMap) do
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(register_id)
    end
    _SP.SPUtil.ResetTable(self.RedDotRegisterIdMap)
  end
end

function c_UMG_CharacterConstellation_DetailsScream:OnCoreTick(deltaTime)
  if self.ActivatePerformTimer and self.ActivatePerformTimer:IsStart() then
    self.ActivatePerformTimer:TickEvent(deltaTime)
  end
end

function c_UMG_CharacterConstellation_DetailsScream:InitText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Currency_Cell_WBP_Common_Title_Txt_Title_Text", 1622010001)
  local characterID = self.DataSystem:GetCurCharacterID()
  local training_module = self:GetTrainingModule()
  local characterName = training_module:GetCharacterNameWithJob(characterID)
  self:SetWidgetLuaBindingValue("UMG_Common_Currency_Cell_WBP_Common_Title_Txt_System_Text", characterName)
end

function c_UMG_CharacterConstellation_DetailsScream:OnConstellationActive(characterInstID, pointIndex)
  if characterInstID ~= self.DataSystem:GetCurCharacterInstID() then
    _SP.Logger.LogError("c_UMG_CharacterConstellation_DetailsScream:OnConstellationActive characterInstID : %d is not equal curCharacterInstID : %d", characterInstID, self.DataSystem:GetCurCharacterInstID())
    return
  end
  self:SwitchActivatePerform(true)
  self.SelectIndex = 0
  self.WidgetBP.UniFallView_Tab:BP_ResetItems(#self.ConstellationInfoList)
  self.DataSystem:ChangeConstellationPointState(pointIndex)
  self.DataSystem:PlayActiveConstellationAudio(pointIndex)
end

function c_UMG_CharacterConstellation_DetailsScream:OnTabEntryInitialized(delegateID, index, widget)
  index = index + 1
  local curConstellationInfo = self.ConstellationInfoList[index]
  if not curConstellationInfo then
    return
  end
  widget.Text_Name_NotSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(curConstellationInfo.Name))
  widget.Text_Name_Selected:SetText(_SP.MultiLanguageManager:GetLanguageTransData(curConstellationInfo.Name))
  widget.Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
  widget.NotSel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local curConstellationLevel = self.PlayerDetailDataModule:GetCharacterConstellationLevel(self.DataSystem:GetCurCharacterInstID())
  if index <= curConstellationLevel then
    widget.Icon_Tab_NotActivated:SetVisibility(UE.ESlateVisibility.Collapsed)
    widget.Icon_Tab_Activated:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    if index == curConstellationLevel + 1 and self.PlayerDetailDataModule:IsActiveConstellationCostEnough(self.DataSystem:GetCurCharacterID()) and self.CurCharacterData and self.CurCharacterData:IsServerData() then
      widget.UMG_Common_RedDot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      widget.UMG_Common_RedDot:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    widget.Icon_Tab_NotActivated:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    widget.Icon_Tab_Activated:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.IconLoader:LoadIcon(string.format(self.ParentSubModule.SubModuleConfig.ActiveConstellationIconPath, index, index), self, self.OnConstellationIconLoaded, index, true)
  self.IconLoader:LoadIcon(string.format(self.ParentSubModule.SubModuleConfig.NotActiveConstellationIconPath, index, index), self, self.OnConstellationIconLoaded, index, false)
  if self.TabBtnClickedBind[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabBtnClickedBind[index])
  end
  self.TabBtnClickedBind[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Select.OnClicked, self, self.OnConstellationSelected, index)
  if index == self.DataSystem:GetSelectConstellationLevel() then
    self:OnConstellationSelected(_, index)
  end
  local training_module = self:GetTrainingModule()
  if training_module and training_module.RedDotUI ~= nil then
    if self.RedDotRegisterIdMap[index] then
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.RedDotRegisterIdMap[index])
      self.RedDotRegisterIdMap[index] = nil
    end
    local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType[string.format("Character_Constellation_Activatable_%d", index)]
    local SlotWidget = widget
    if nil ~= RedDotType and nil ~= SlotWidget and self.CurCharacterData then
      self.RedDotRegisterIdMap[index] = training_module.RedDotUI:RegisterRedDotWidget(RedDotType, SlotWidget.UMG_Common_RedDot, self.CurCharacterData.inst_id)
    end
  end
end

function c_UMG_CharacterConstellation_DetailsScream:OnConstellationSelected(delegateID, index)
  if self.SelectIndex == index then
    return
  end
  local lastWidget = self.WidgetBP.UniFallView_Tab:GetEntryWidgetFromItem(self.SelectIndex - 1)
  if lastWidget then
    lastWidget.Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
    lastWidget.NotSel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local widget = self.WidgetBP.UniFallView_Tab:GetEntryWidgetFromItem(index - 1)
  if widget then
    widget.Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    widget.NotSel:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.SelectIndex = index
  self.DataSystem:SetSelectConstellationLevel(index, true)
  self.WidgetBP.UniFallView_Tab:BP_SetSelectedItem(index - 1)
  self:UpdateConstellationDetails()
end

function c_UMG_CharacterConstellation_DetailsScream:OnConstellationIconLoaded(texture, index, bActive)
  local widget = self.WidgetBP.UniFallView_Tab:GetEntryWidgetFromItem(index - 1)
  if widget then
    if bActive then
      widget.Icon_Tab_Activated:SetBrushFromTexture(texture)
    else
      widget.Icon_Tab_NotActivated:SetBrushFromTexture(texture)
    end
  end
end

function c_UMG_CharacterConstellation_DetailsScream:UpdateConstellationDetails()
  local ConstellationInfo = self.ConstellationInfoList[self.SelectIndex]
  if not ConstellationInfo then
    return
  end
  local args = {
    WidgetBP = self.WidgetBP.CharC_Info,
    AnimationName = "Switch_In",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  local RomaText = _SP.LocalizeUtil.GetRomaNumberText(self.SelectIndex)
  self:PlayUserWidgetAnimation(args)
  self:SetWidgetLuaBindingLocalizedText("CharC_Info_Text_Name_Text", ConstellationInfo.Name)
  self:SetWidgetLuaBindingLocalizedText("CharC_Info_Text_Level_Text", 1622010003, nil, RomaText)
  self:SetWidgetLuaBindingLocalizedText("CharC_Info_Text_Desc_Text", ConstellationInfo.EffectDescription, nil, table.unpack(ConstellationInfo.EffectDescriptionParams or {}))
  self:SetWidgetLuaBindingLocalizedText("CharC_Info_CharShow_IntroTitle_Text_Introduction_Text", 1622010004)
  if self.CurCharacterData and self.CurCharacterData:IsServerData() then
    local curConstellationLevel = self.PlayerDetailDataModule:GetCharacterConstellationLevel(self.DataSystem:GetCurCharacterInstID())
    if curConstellationLevel >= self.SelectIndex then
      self.WidgetBinding.CharC_Info_Btn_Activate_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.CharC_Info_Btn_LimitedText_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.CharC_Info_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = 1
      self:SetWidgetLuaBindingLocalizedText("CharC_Info_Btn_LimitedText_Text_Limited_Text", 1622010005)
      self.WidgetBinding.CharC_Info_CharShow_IntroTitle_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.CharC_Info_UniFallView_Item_Visibility = UE.ESlateVisibility.Collapsed
    elseif self.SelectIndex == curConstellationLevel + 1 then
      self.WidgetBinding.CharC_Info_CharShow_IntroTitle_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.CharC_Info_UniFallView_Item_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.CharC_Info_Btn_Activate_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.CharC_Info_Btn_LimitedText_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.CharC_Info_Btn_Activate_bDisable = false
      local costItemInfo = self.PlayerDetailDataModule:GetActiveConstellationCostInfo(self.DataSystem:GetCurCharacterID(), self.SelectIndex)
      if costItemInfo then
        self.CostItemInfo = costItemInfo
        self.WidgetBP.CharC_Info.UniFallView_Item:BP_SetListItems(1)
        if costItemInfo.NeedNum > costItemInfo.OwnNum then
          self.WidgetBinding.CharC_Info_Btn_Activate_bDisable = true
        end
      end
      self:SetWidgetLuaBindingLocalizedText("CharC_Info_Btn_Activate_Text_Info_Text", 1622010006)
    else
      self.WidgetBinding.CharC_Info_CharShow_IntroTitle_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.CharC_Info_UniFallView_Item_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.CharC_Info_Btn_Activate_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.CharC_Info_Btn_LimitedText_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.CharC_Info_Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = 0
      self:SetWidgetLuaBindingLocalizedText("CharC_Info_Btn_LimitedText_Text_Limited_Text", 1622010007)
    end
  else
    self.WidgetBinding.CharC_Info_CharShow_IntroTitle_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CharC_Info_UniFallView_Item_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CharC_Info_Btn_Activate_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CharC_Info_Btn_LimitedText_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_CharacterConstellation_DetailsScream:SwitchActivatePerform(bSwitch)
  if bSwitch then
    if not self.CoreTickHandle then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
    end
    self.ActivatePerformTimer:Start(false, self.DataSystem:GetActivatePerformDuration())
    _SP.UIManager:DisableInput("c_UMG_CharacterConstellation_DetailsScream")
    self:PlayAnimation("Fade_Out")
  else
    if self.CoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
    self:PlayAnimation("Fade_In")
    _SP.UIManager:EnableInput("c_UMG_CharacterConstellation_DetailsScream")
  end
end

function c_UMG_CharacterConstellation_DetailsScream:OnItemEntryInitialized(delegateID, index, widget)
  index = index + 1
  if not self.CostItemInfo then
    _SP.Logger.LogError("c_UMG_CharacterConstellation_DetailsScream:OnItemEntryInitialized itemInfo is nil. index : %d", index)
    return
  end
  local textNum = string.format("%d/%d", self.CostItemInfo.OwnNum, self.CostItemInfo.NeedNum)
  if self.CostItemInfo.NeedNum > self.CostItemInfo.OwnNum then
    textNum = string.format("<S_Red24>%d</>/%d", self.CostItemInfo.OwnNum, self.CostItemInfo.NeedNum)
  end
  if self.IconLoadBind[index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.IconLoadBind[index])
  end
  self.IconLoadBind[index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, self.CostItemInfo.ItemID, textNum, nil, true)
  if self.ItemBtnClickedBind[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemBtnClickedBind[index])
  end
  self.ItemBtnClickedBind[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.ButtonClickedEvent, self, self.OnItemClicked, index)
  _SP.UIManager:SetNavigationContextId(widget, 1, false)
end

function c_UMG_CharacterConstellation_DetailsScream:OnItemClicked(delegateID, index)
  self:ReportClickAction(3)
  if not self.CostItemInfo then
    return
  end
  local a = {}
  a[#a + 1] = self.CostItemInfo.ItemID
  local args = {ItemListIds = a, CurClickIndex = index}
  self:GetTrainingModule():OnShowPropsTips(args, "MainHUD_CharacterShow")
end

function c_UMG_CharacterConstellation_DetailsScream:BindEvent_UMG_Common_Currency_Cell_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.DataSystem:SwitchConstellationDetailPanelState(false)
end

function c_UMG_CharacterConstellation_DetailsScream:BindEvent_CharC_Info_Btn_Activate_ButtonClickedEvent()
  self:ReportClickAction(2)
  if not self.PlayerDetailDataModule:IsActiveConstellationCostEnough(self.DataSystem:GetCurCharacterID()) then
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      return
    end
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    if PopupSystem then
      PopupSystem:ShowToastWidgetByID(1010900139)
    end
    return
  end
  self.PlayerDetailDataModule:Request_ActiveConstellation(self.DataSystem:GetCurCharacterInstID(), self.SelectIndex)
end

function c_UMG_CharacterConstellation_DetailsScream:ReportClickAction(button_name)
  if self.PlayerDetailDataModule == nil then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = training_module:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  local level = self.PlayerDetailDataModule:GetCharacterConstellationLevel(character_data.inst_id)
  local event_data = training_module:BorrowReportTable()
  event_data.star_id = self.SelectIndex
  if level >= self.SelectIndex then
    event_data.status = 1
  elseif self.SelectIndex == level + 1 then
    event_data.status = 4
    local costItemInfo = self.PlayerDetailDataModule:GetActiveConstellationCostInfo(character_data.character_id, self.SelectIndex)
    if nil ~= costItemInfo and costItemInfo.NeedNum <= costItemInfo.OwnNum then
      event_data.status = 2
    end
  else
    event_data.status = 3
  end
  event_data.button_name = button_name
  training_module:ReportCharacterTraining("Click", "Constellation", "Constellation_Sub_Click", event_data)
end

return c_UMG_CharacterConstellation_DetailsScream
