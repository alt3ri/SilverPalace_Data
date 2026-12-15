local v_CharacterTraining_Tab = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/View/v_CharacterTraining_Tab")
local v_CharacterTraining_HeadIcon = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/View/v_CharacterTraining_HeadIcon")
local c_UMG_CharacterShow_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterShow_Main:OnConstruct()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._is_background_showing = false
  self._is_main_frame_showing = false
  self._is_loading_pending = false
  self._view_tabs = {}
  self._view_head_icons = {}
  self._focused_tab_index = -1
  self._focused_training_tab = nil
end

function c_UMG_CharacterShow_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Slot_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Barrier_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self._sequence_system = self:GetSubModuleSystem("Sequence")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.TabList = self.WidgetBP.UMG_CharacterShow_Tab.UniFallView_TabL
  if self.TabList ~= nil then
    self._tab_initialized_delegate_id = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.TabList.BP_OnEntryInitialized, self, self._OnTabInitialized)
    self._tab_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryReleased, self, self._OnTabReleased)
    self._tab_selection_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabList.BP_OnItemSelectionChanged, self, self._OnTabSelectionChanged)
  else
    _SP.Logger.LogError("c_UMG_CharacterShow_Main:OnInitialize: Tab list not found")
  end
  self.HeadIconList = self.WidgetBP.UMG_Common_Top_Character.UMG_Common_Character_Tab_PC.UniFallView_HeadList
  if nil ~= self.HeadIconList then
    self._head_icon_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HeadIconList.BP_OnEntryInitialized, self, self._OnHeadIconInitialized)
    self._head_icon_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HeadIconList.BP_OnEntryReleased, self, self._OnHeadIconReleased)
  else
    _SP.Logger.LogError("c_UMG_CharacterShow_Main:OnInitialize: Head icon list not found")
  end
  local current_tab = self.ParentSubModule:GetCurrentTrainingTab()
  self._focused_training_tab = current_tab
  local current_tab_index = self.ParentSubModule:GetTrainingTabIndex(current_tab)
  if nil ~= current_tab_index then
    self._focused_tab_index = current_tab_index - 1
  end
  local tab_cfg_list = self.ParentSubModule:BorrowTempTable()
  self.ParentSubModule:GetCurrentTrainingTabConfigList(tab_cfg_list)
  for index, tab_cfg in ipairs(tab_cfg_list) do
    local view_tab = v_CharacterTraining_Tab.New(self)
    view_tab:SetTabIndex(index - 1)
    view_tab:SetTabConfig(tab_cfg, true)
    self._view_tabs[index] = view_tab
    if current_tab == tab_cfg.Tab and self.TabList ~= nil then
      self.TabList:BP_SetSelectedItem(index - 1)
    end
  end
  self.ParentSubModule:ReturnTempTable(tab_cfg_list)
  local character_data_list = self.ParentSubModule:GetCharacterDataList()
  for index, character_data in ipairs(character_data_list) do
    local view_head_icon = v_CharacterTraining_HeadIcon.New(self)
    view_head_icon:SetTeamType(self.ParentSubModule:GetCharacterTeamType(character_data.inst_id))
    view_head_icon:SetInstID(character_data.inst_id)
    self._view_head_icons[index] = view_head_icon
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Txt_Key_Text", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Txt_Key_Text", 1000001006)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_InputPrompt_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Txt_Key_Text", 1000001216)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Txt_Key_Text", 1000001204)
  self.SM_TextMask = self.ParentSubModule:GetOtherSubModule("TextMask")
  self.RegisteredTextMaskIDs = {}
end

function c_UMG_CharacterShow_Main:OnShow()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if self.TabList ~= nil then
    self.TabList:SetVisibility(UE.ESlateVisibility.Visible)
    local tab_count = #self._view_tabs
    if tab_count > 1 then
      self.TabList:BP_SetListItems(tab_count)
    else
      self.TabList:ClearItems()
    end
  end
  if nil ~= self.HeadIconList then
    self.HeadIconList:SetVisibility(UE.ESlateVisibility.Visible)
    local head_icon_count = #self._view_head_icons
    if head_icon_count > 0 then
      self.HeadIconList:BP_SetListItems(head_icon_count)
    else
      self.HeadIconList:ClearItems()
    end
  end
  self:RefreshTabSelection(false, true)
  local func_cfg = self.ParentSubModule:GetCurrentTrainingFuncConfig()
  if nil ~= func_cfg then
    if self:_IsMotiveFunction(func_cfg.Function) then
      self:_ShowBackground(true, false, false, "Details_Bg_In")
    end
    self:_ShowMainFrame(not not func_cfg.ShowMainFrame, true, true)
  else
    self:_ShowBackground(nil ~= self._sequence_system and not self._sequence_system:IsPrepareSequence() and not self._sequence_system:IsPlayingSequence(), true, true)
  end
  self.WidgetBP.Slot_List:AddChild(self.ViewModel:GetWidgetBlueprintObject("UMG_CharacterShow_CharList"))
  self:_UpdateTitle()
  self._switch_end_bind_id = self.ParentSubModule:RegisterSwitchEndDelegate(self, self._OnSwitchEnd)
end

function c_UMG_CharacterShow_Main:OnHidden()
  self:_OnSwitchEnd(false)
  if self._switch_end_bind_id ~= nil then
    self.ParentSubModule:UnRegisterSwitchEndDelegate(self._switch_end_bind_id)
    self._switch_end_bind_id = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
  self:ClearTextMaskChangedHandle()
end

function c_UMG_CharacterShow_Main:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Visibility = UE.ESlateVisibility.Collapsed
  elseif 1 == InputDeviceType then
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_CharacterShow_Main:_OnTabSelectionChanged(delegate_id, index, is_selected)
  if true ~= is_selected or nil == index or index < 0 then
    return
  end
  self:_SetFocusedTabIndex(index)
end

function c_UMG_CharacterShow_Main:_SetFocusedTabIndex(index)
  local view_tab = self._view_tabs[index + 1]
  local tab_cfg = nil ~= view_tab and view_tab:GetTabConfig() or nil
  if nil == tab_cfg then
    return
  end
  if self._focused_tab_index == index and self._focused_training_tab == tab_cfg.Tab then
    return
  end
  self._focused_tab_index = index
  self._focused_training_tab = tab_cfg.Tab
  self:UpdateSelected()
end

function c_UMG_CharacterShow_Main:SetFocusedTabByIndex(index)
  self:_SetFocusedTabIndex(index)
end

function c_UMG_CharacterShow_Main:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.TabList then
    self.TabList:ClearItems()
    self.TabList = nil
  end
  if nil ~= self.HeadIconList then
    self.HeadIconList:ClearItems()
    self.HeadIconList = nil
  end
  if nil ~= self._tab_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._tab_initialized_delegate_id)
    self._tab_initialized_delegate_id = nil
  end
  if nil ~= self._tab_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._tab_released_delegate_id)
    self._tab_released_delegate_id = nil
  end
  if nil ~= self._tab_selection_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._tab_selection_delegate_id)
    self._tab_selection_delegate_id = nil
  end
  if nil ~= self._head_icon_initialized_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._head_icon_initialized_delegate_id)
    self._head_icon_initialized_delegate_id = nil
  end
  if nil ~= self._head_icon_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._head_icon_released_delegate_id)
    self._head_icon_released_delegate_id = nil
  end
  self:ClearTextMaskChangedHandle()
end

function c_UMG_CharacterShow_Main:_OnTabInitialized(delegate_id, index, widget)
  index = index + 1
  local view_tab = self._view_tabs[index]
  if nil ~= view_tab then
    view_tab:Attach(widget)
  else
    _SP.Logger.LogError("c_UMG_CharacterShow_Main:_OnTabInitialized: Tab not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterShow_Main:_OnTabReleased(delegate_id, index, widget)
  index = index + 1
  local view_tab = self._view_tabs[index]
  if nil ~= view_tab then
    view_tab:Detach()
  else
    _SP.Logger.LogError("c_UMG_CharacterShow_Main:_OnTabReleased: Tab not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterShow_Main:_OnHeadIconInitialized(delegate_id, index, widget)
  index = index + 1
  local view_head_icon = self._view_head_icons[index]
  if nil ~= view_head_icon then
    view_head_icon:Attach(widget)
  else
    _SP.Logger.LogError("c_UMG_CharacterShow_Main:_OnHeadIconInitialized: Tab not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterShow_Main:_OnHeadIconReleased(delegate_id, index, widget)
  index = index + 1
  local view_head_icon = self._view_head_icons[index]
  if nil ~= view_head_icon then
    view_head_icon:Detach()
  else
    _SP.Logger.LogError("c_UMG_CharacterShow_Main:_OnHeadIconReleased: Tab not found by index = %s", tostring(index))
  end
end

function c_UMG_CharacterShow_Main:_SetBackgroundVisibility(visible)
  self.WidgetBP.Img_Bg:SetVisibility(visible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Hidden)
end

function c_UMG_CharacterShow_Main:_SetMainFrameVisibility(visible)
  local animationName = visible and "Common_In" or "Common_Out"
  self.WidgetBP.UMG_Common_Top_Character:PlayAnimation(self.WidgetBP.UMG_Common_Top_Character[animationName])
  self.WidgetBP.UMG_CharacterShow_Tab:PlayAnimation(self.WidgetBP.UMG_CharacterShow_Tab[animationName])
end

function c_UMG_CharacterShow_Main:_ShowBackground(show, immediately, force, animation_name)
  if self._is_background_showing == show and not force then
    return
  end
  self._is_background_showing = show
  if show then
    self:PlayAnimation(animation_name or "Bg_In", immediately and 1.25 or 0)
    self:_SetBackgroundVisibility(true)
  else
    self:PlayAnimation(animation_name or "Bg_Out", immediately and 0.1 or 0)
  end
end

function c_UMG_CharacterShow_Main:_ShowMainFrame(show, immediately, force, training_func_current)
  if self._is_main_frame_showing == show and not force then
    return
  end
  self._is_main_frame_showing = show
  if self.TabList ~= nil then
    self.TabList:SetVisibility(show and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Hidden)
  end
  if nil ~= self.HeadIconList then
    self.HeadIconList:SetVisibility(show and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Hidden)
  end
  if show then
    self:PlayAnimation("Switch_In", immediately and 0.7 or 0)
    self:_SetMainFrameVisibility(true)
  elseif training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select then
    self:_SetMainFrameVisibility(false)
  else
    self:PlayAnimation("Switch_Out", immediately and 0.6 or 0)
  end
end

function c_UMG_CharacterShow_Main:IsPreviewData()
  local CharacterTrainingModule = self:GetOtherSubModule("CharacterTraining")
  if not CharacterTrainingModule then
    return false
  end
  local CharacterData = CharacterTrainingModule:GetCurrentCharacterData()
  if not CharacterData then
    return false
  end
  return CharacterData:IsPreviewData()
end

function c_UMG_CharacterShow_Main:RegistertTextMaskChanged(TextMaskID, Callback)
  self.RegisteredTextMaskIDs[TextMaskID] = Callback
  if self.SM_TextMask and not self.TextMaskStateChangedHandleID then
    self.TextMaskStateChangedHandleID = self.SM_TextMask:RegisterTextMaskStateChanged(self, self.OnTextMaskChanged)
  end
end

function c_UMG_CharacterShow_Main:ClearTextMaskChangedHandle()
  if self.SM_TextMask and self.TextMaskStateChangedHandleID then
    self.SM_TextMask:UnRegisterTextMaskStateChanged(self.TextMaskStateChangedHandleID)
    self.TextMaskStateChangedHandleID = nil
    self.RegisteredTextMaskIDs = {}
  end
end

function c_UMG_CharacterShow_Main:OnTextMaskChanged(TextMaskID, bRevealed)
  if self.RegisteredTextMaskIDs[TextMaskID] and bRevealed then
    self.RegisteredTextMaskIDs[TextMaskID](self)
  end
end

function c_UMG_CharacterShow_Main:_UpdateTitle()
  local training_func_cfg = self.ParentSubModule:GetCurrentTrainingFuncConfig()
  if self:IsPreviewData() then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1971000005)
    if training_func_cfg and training_func_cfg.Title ~= nil then
      local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(training_func_cfg.Title)
      if not bHasTranslated then
        self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text", training_func_cfg.Title)
      else
        self:SetWidgetLuaBindingValue("UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text", TransContent)
      end
    else
      self:SetWidgetLuaBindingValue("UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text", "")
    end
    self.WidgetBP.UMG_Common_Top_Character.Btn_View:SetVisibility(UE.ESlateVisibility.Hidden)
    self.WidgetBP.UMG_Common_Top_Character.InputPrompt:SetVisibility(UE.ESlateVisibility.Hidden)
    self.WidgetBP.UMG_Common_Top_Character.InputPrompt:SetRenderOpacity(0)
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.ParentSubModule:GetCurrentCharacterName() or "")
  if nil == training_func_cfg then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
    return
  end
  if training_func_cfg.Title ~= nil then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", training_func_cfg.Title)
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
  end
  self:ClearTextMaskChangedHandle()
  local NameWithJobTransID = self.ParentSubModule:GetCurrentCharacterNameWithJobTransID()
  local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(self.WidgetBP.UMG_Common_Top_Character.WBP_Common_Title.Txt_System, NameWithJobTransID)
  if not bHasTranslated then
    local curCharacterName = self.ParentSubModule:GetCurrentCharacterNameWithJob() or ""
    self:SetWidgetLuaBindingValue("UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text", curCharacterName)
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text", TransContent)
    local MaskID = _SP.UIUtil.GetTextMaskID(NameWithJobTransID)
    if MaskID then
      self:RegistertTextMaskChanged(MaskID, self._UpdateTitle)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterShow_Main:_UpdateTitle Get MaskID with NameWithJobTransID failed pls check %s", tostring(NameWithJobTransID))
    end
  end
end

function c_UMG_CharacterShow_Main:_IsMotiveFunction(training_func)
  local CharacterTrainingFunction = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction
  return training_func == CharacterTrainingFunction.Motive or training_func == CharacterTrainingFunction.MotiveSelect or training_func == CharacterTrainingFunction.MotiveLevelUp or training_func == CharacterTrainingFunction.MotiveLevelCost or training_func == CharacterTrainingFunction.MotiveLevelBreak
end

function c_UMG_CharacterShow_Main:_NeedUpdateTab(training_func)
  return training_func ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.SkillDetails
end

function c_UMG_CharacterShow_Main:_OnCharacterOrFunctionChanged(training_func_current, training_func_before)
  self:_UpdateTitle()
  local func_cfg = self.ParentSubModule:GetCurrentTrainingFuncConfig() or nil
  if nil ~= func_cfg then
    self:_ShowMainFrame(not not func_cfg.ShowMainFrame, (training_func_current ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp or training_func_before ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentSkill) and (training_func_current ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentSkill or training_func_before ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.TalentLevelUp), nil, training_func_current)
  end
  if training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveSelect and training_func_before == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Identity then
    self:_ShowBackground(true, false, false, "Details_Bg_In")
  elseif training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Identity and training_func_before == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveSelect then
    self:_ShowBackground(false, false, false, "Details_Bg_Out")
  else
    local is_motive_func = false
    if nil ~= func_cfg then
      is_motive_func = self:_IsMotiveFunction(func_cfg.Function) or func_cfg.Function == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select and self.ParentSubModule:GetLastTrainingFunction() == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Motive
    end
    self:_ShowBackground(is_motive_func or nil ~= self._sequence_system and not self._sequence_system:IsPrepareSequence() and not self._sequence_system:IsPlayingSequence(), not is_motive_func and training_func_before ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Motive)
  end
  if self._is_main_frame_showing then
    if nil == func_cfg or self:_NeedUpdateTab(func_cfg.Function) then
      for _, view_tab in ipairs(self._view_tabs) do
        view_tab:UpdateSelected()
      end
    end
    for _, view_head_icon in ipairs(self._view_head_icons) do
      view_head_icon:UpdateSelected()
    end
  end
end

function c_UMG_CharacterShow_Main:GetSelectedTrainingTab()
  return self.ParentSubModule:GetCurrentTrainingTab()
end

function c_UMG_CharacterShow_Main:GetFocusedTrainingTab()
  if self._focused_training_tab ~= nil then
    return self._focused_training_tab
  end
  return self.ParentSubModule:GetCurrentTrainingTab()
end

function c_UMG_CharacterShow_Main:RefreshTabSelection(force, sync_tab_list)
  if sync_tab_list then
    self:UpdateSelectedTabIndex()
  end
  self:UpdateSelected(force)
end

function c_UMG_CharacterShow_Main:UpdateSelectedTabIndex()
  local current_tab = self:GetSelectedTrainingTab()
  local index = self.ParentSubModule:GetTrainingTabIndex(current_tab)
  self._focused_training_tab = current_tab
  self._focused_tab_index = nil ~= index and index - 1 or -1
  if nil == index or not self.TabList then
    return
  end
  self.TabList:BP_SetSelectedItem(index - 1)
end

function c_UMG_CharacterShow_Main:UpdateSelected(force)
  for _, view_tab in ipairs(self._view_tabs) do
    view_tab:UpdateSelected(force)
  end
  for _, view_head_icon in ipairs(self._view_head_icons) do
    view_head_icon:UpdateSelected()
  end
end

function c_UMG_CharacterShow_Main:UpdateSelectedCharacterIndex()
  local index = self.ParentSubModule:GetCurrentCharacterIndex()
  if nil == index then
    return
  end
  self.HeadIconList:BP_SetSelectedItem(index - 1)
end

function c_UMG_CharacterShow_Main:Bg_Out_OnAnimationEnd()
  self:_SetBackgroundVisibility(self._is_background_showing)
end

function c_UMG_CharacterShow_Main:Details_Bg_Out_OnAnimationEnd()
  self:_SetBackgroundVisibility(self._is_background_showing)
end

function c_UMG_CharacterShow_Main:Switch_Out_OnAnimationEnd()
  self:_SetMainFrameVisibility(self._is_main_frame_showing)
end

function c_UMG_CharacterShow_Main:OnTrainingTabOpen(character_data_current, training_func_current, training_func_before, params)
  self:_OnCharacterOrFunctionChanged(training_func_current, training_func_before)
  self:RefreshTabSelection()
end

function c_UMG_CharacterShow_Main:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  self:_OnCharacterOrFunctionChanged(training_func_current, training_func_before)
  self:RefreshTabSelection()
end

function c_UMG_CharacterShow_Main:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
  self:_OnCharacterOrFunctionChanged()
  if nil ~= character_data_current then
    for _, view_tab in ipairs(self._view_tabs) do
      view_tab:SetCurrentCharacterInstID(character_data_current.inst_id)
    end
  end
  local index = self.ParentSubModule:GetCurrentCharacterIndex()
  if nil ~= index then
    self.HeadIconList:BP_ScrollItemIntoView(index - 1)
  end
end

function c_UMG_CharacterShow_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  if not UIInputEvent then
    return false
  end
  if not bIsTrigger then
    return false
  end
  local Key = UIInputEvent.InputLogicKey
  local curCharacterIndex = self.ParentSubModule:GetCurrentCharacterIndex()
  if not curCharacterIndex then
    _SP.Logger.LogWarn("c_UMG_CharacterShow_Main:OnKeyHappened_UIManager curCharacterIndex is nil.")
    return false
  end
  local character_data_list = self.ParentSubModule:GetCharacterDataList()
  if nil == character_data_list or #character_data_list <= 0 then
    return false
  end
  if curCharacterIndex > #character_data_list then
    return false
  end
  local toCharacterIndex = 1
  if Key == InputLogicKey.LK_Key_Q then
    if curCharacterIndex > 1 then
      toCharacterIndex = curCharacterIndex - 1
    else
      toCharacterIndex = #character_data_list
    end
    local character_inst_id = character_data_list[toCharacterIndex] and character_data_list[toCharacterIndex].inst_id or 0
    self.ParentSubModule:SwitchCharacter(character_inst_id)
    return true
  elseif Key == InputLogicKey.LK_Key_E then
    if curCharacterIndex == #character_data_list then
      toCharacterIndex = 1
    else
      toCharacterIndex = curCharacterIndex + 1
    end
    local character_inst_id = character_data_list[toCharacterIndex] and character_data_list[toCharacterIndex].inst_id or 0
    self.ParentSubModule:SwitchCharacter(character_inst_id)
    return true
  end
end

function c_UMG_CharacterShow_Main:OnRootSwitchPending_Base(inst_id, training_func, params)
  self._is_loading_pending = true
  self:UpdateSelected()
  self:StopAnimation("Loading_Out")
  self:PlayAnimation("Loading_In")
  self:SetWidgetLuaBindingValue("Btn_Barrier_Visibility", UE.ESlateVisibility.Visible)
end

function c_UMG_CharacterShow_Main:OnRootSwitchPendingFinish_Base(is_match, inst_id, training_func, params)
  if is_match then
    self._is_loading_pending = false
    self:StopAnimation("Loading_In")
    self:PlayAnimation("Loading_Out")
    self:SetWidgetLuaBindingValue("Btn_Barrier_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterShow_Main:_OnSwitchEnd(result)
  self:RefreshTabSelection(true, not result)
  if result or not self._is_loading_pending then
    return
  end
  self._is_loading_pending = false
  self:StopAnimation("Loading_In")
  self:PlayAnimation("Loading_Out")
  self:SetWidgetLuaBindingValue("Btn_Barrier_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterShow_Main:BindEvent_UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_ButtonClickedEvent()
  self.ParentSubModule:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select)
end

function c_UMG_CharacterShow_Main:BindEvent_UMG_Common_Top_Character_Btn_View_ButtonClickedEvent()
  self.ParentSubModule:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select)
end

function c_UMG_CharacterShow_Main:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_CharacterShow_Main:GetTabWidgetByModuleName(ModuleName)
  for Index, TabData in pairs(self._view_tabs) do
    if TabData._tab_cfg and TabData._tab_cfg.SubModuleName == ModuleName then
      local Widget = self.TabList:GetEntryWidgetFromItem(Index - 1)
      if Widget then
        return Widget
      else
        return nil
      end
    end
  end
  return nil
end

function c_UMG_CharacterShow_Main:GetCharWidgetByCharacterID(CharacterID)
  local CharacterTrainingModule = self:GetOtherSubModule("CharacterTraining")
  if not CharacterTrainingModule then
    return nil
  end
  local isMainChar = 1001 == CharacterID or 1002 == CharacterID
  for index, charData in pairs(self._view_head_icons) do
    local instId = charData._inst_id
    local TableID = CharacterTrainingModule:GetCharacterTableID(instId)
    local isMatch = TableID == CharacterID or isMainChar and (1001 == TableID or 1002 == TableID)
    if isMatch then
      local widget = self.HeadIconList:GetEntryWidgetFromItem(index - 1)
      return widget
    end
  end
  return nil
end

function c_UMG_CharacterShow_Main:_LockNavigation()
  if self.TabList ~= nil then
    local index = self.ParentSubModule:GetTrainingTabIndex(self.ParentSubModule:GetCurrentTrainingTab())
    if nil ~= index and index > 0 then
      index = index - 1
      self.TabList:LockListNavigation(index, index)
    end
  end
  if nil ~= self.HeadIconList then
    local index = self.ParentSubModule:GetCurrentCharacterIndex()
    if nil ~= index and index > 0 then
      index = index - 1
      self.HeadIconList:LockListNavigation(index, index)
    end
  end
end

function c_UMG_CharacterShow_Main:_UnlockNavigation()
  if self.TabList ~= nil then
    self.TabList:UnlockListNavigation()
  end
  if nil ~= self.HeadIconList then
    self.HeadIconList:UnlockListNavigation()
  end
end

return c_UMG_CharacterShow_Main
