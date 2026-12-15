local c_UMG_CharacterMotive_Main = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterMotive_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Unfold_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyMotive_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyMotive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FilterGroup_WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deepen_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Switch_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharMotive_CompareInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyCompare_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyCompare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Switch_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Deepen_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharMotive_Info_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharMotive_Info_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharMotive_CompareInfo_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FilterGroup_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_CompareBtn_Overlay_Comparison_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_CompareBtn_Text_Comparison_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_CompareBtn_Overlay_Collapse_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_CompareBtn_Text_Collapse_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_CompareBtn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_235_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_SwitchCard_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.bindShowFilter = self.ParentSubModule:RegisterShowFilterMotiveDelegate(self, self.OnFilterMotiveList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TrainingModule = self.ParentSubModule:GetTrainingModule()
  self.bindClick = {}
  self.btnSortBinds = {}
  self.checkBoxSortBinds = {}
  self.curCharacterData = {}
  self.SortIndex = 1
  self.SortOrder = 2
  self.SortData = {}
  self.SortIDList = {}
  self.curSeleMotive = 0
  self.isShowSort = false
  self.hasMotive = false
  self._sort_out_tick_bind = nil
  self._sort_out_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._sort_out_timer:Bind(self, self._OnSortOutEnd)
  self.FilterGroupController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.FilterGroup)
  if not self.FilterGroupController then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Main:OnInitialize FilterGroupController is nil")
  end
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_SwitchCard_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("FilterGroup_Key_Console_Txt_Key_Text", 1000001025)
end

function c_UMG_CharacterMotive_Main:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterMotive_Main:OnShow()
  local EndTime = self.WidgetBP.Compare_Out:GetEndTime()
  self:PlayAnimation("Compare_Out", EndTime)
  self.ShowItemBPDelegateList = {}
  self.WidgetBP.CharMotive_Info:PlayAnimation(self.WidgetBP.CharMotive_Info.Start_In)
  self.isShowCompare = false
  self.WidgetBP.Btn_Compare:WBPSetActive(self.isShowCompare)
  self.WidgetBinding.CharShow_CompareBtn_Text_Comparison_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900043)
  self.WidgetBinding.CharShow_CompareBtn_Text_Collapse_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900044)
  self.WidgetBinding.CharShow_CompareBtn_Overlay_Collapse_Visibility = self.isShowCompare and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CharShow_CompareBtn_Overlay_Comparison_Visibility = self.isShowCompare and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  if not self.MotiveInfo then
    self.MotiveInfo = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MotiveInfoClass).New(self.ParentSubModule, self.WidgetBP.CharMotive_Info, 1)
  end
  if not self.MotiveInfoCompare then
    self.MotiveInfoCompare = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MotiveInfoClass).New(self.ParentSubModule, self.WidgetBP.CharMotive_CompareInfo, 2)
  end
  self.MotiveCard = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MotiveCardClass).New(self.ParentSubModule, self.WidgetBP.CharMotive_Card)
  self.motiveDataChanged = self.PlayerDetailDataModule:RegisterOnCharacterEquippedMotiveChange(self, self.OnSwitchLastFunction)
  if self.bindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
    self.bindMotiveLocked = nil
  end
  self.bindMotiveLocked = self.PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnShowLocked)
  self.isShowSort = false
  self.WidgetBinding.HorizontalBox_235_Visibility = UE.ESlateVisibility.Collapsed
  self:_SetSortPanelState(false, true)
  self.curCharacterData = self:GetCurrentCharacterData()
  if self.curCharacterData and self.curCharacterData.motive_uniq_id and self.curCharacterData.motive_uniq_id > 0 then
    local motiveData = self.PlayerDetailDataModule:GetMotiveData(self.curCharacterData.motive_uniq_id)
    if motiveData and motiveData.MotiveType then
      if motiveData.MotiveType == _SP.DataManager.DataEnumTypeConfig.MotiveType.Souvenir then
        self.CurrentTab = 2
      else
        self.CurrentTab = 1
      end
    end
  end
  self:OnShowTitle()
  self:OnSetMotiveCompare()
  self:OnShowSortList()
  self:OnGetMotiveList()
  self.WidgetBP.FilterGroup.WBP_Common_Reverse_Cell:WBPSetState(self.SortOrder - 1)
  self:SetWidgetLuaBindingLocalizedText("Btn_Switch_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Deepen_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("CharShow_CompareBtn_UMG_InputPrompt_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("CharMotive_Info_UMG_InputPrompt_Txt_Key_Text", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Txt_Key_Text", 1000001003)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharMotive_CompareInfo, 1, false)
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.FilterGroup, 5, false)
end

function c_UMG_CharacterMotive_Main:OnShowTitle()
  local training_func_cfg = self.TrainingModule:GetCurrentTrainingFuncConfig()
  if nil == training_func_cfg then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
    return
  end
  if nil ~= training_func_cfg.Title then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", training_func_cfg.Title)
  else
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Main:OnShowTitle: Title not found in C_CharacterTrainingFuncTable at row with ID = %s", tostring(training_func_cfg.ID))
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", "")
  end
end

function c_UMG_CharacterMotive_Main:OnShowLocked(UID, LockState)
  local Index
  local IsLocked = false
  local MotiveLockState = 0
  if type(LockState) == "number" then
    IsLocked = 1 == LockState
    MotiveLockState = LockState
  else
    IsLocked = LockState
    MotiveLockState = LockState and 1 or 0
  end
  for k, v in ipairs(self.motiveList) do
    if v.UniqueID == UID then
      v.LockState = MotiveLockState
      Index = k
      break
    end
  end
  if Index then
    local Widget = self.WidgetBP.UniFallView_Motive:GetEntryWidgetFromItem(Index - 1)
    if Widget then
      local ItemWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
      local isShowLock = IsLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
      ItemWidget.ItemState:SetVisibility(isShowLock)
      ItemWidget.ItemState:WBPSetActive(IsLocked)
    end
  end
end

function c_UMG_CharacterMotive_Main:_OnTitleIconLoaded(icon_texture)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture", icon_texture)
end

function c_UMG_CharacterMotive_Main:OnSwitchLastFunction(inst_id, motiveUID)
  if inst_id == self.curCharacterData.inst_id then
    self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  end
end

function c_UMG_CharacterMotive_Main:OnShowCharacterMotive()
  self.curCharacterData = self:GetCurrentCharacterData()
  self:OnSetMotiveCompare()
  self:OnGetMotiveList()
end

function c_UMG_CharacterMotive_Main:OnSetMotiveCompare()
  self.hasMotive = self.curCharacterData and self.curCharacterData.motive_uniq_id and 0 ~= self.curCharacterData.motive_uniq_id
  if self.hasMotive then
    self.WidgetBinding.CharMotive_CompareInfo_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.EmptyCompare_Visibility = UE.ESlateVisibility.Collapsed
    self.MotiveInfoCompare:SetMotiveUID(self.curCharacterData.motive_uniq_id, true)
  else
    self.WidgetBinding.CharMotive_CompareInfo_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.EmptyCompare_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.EmptyCompare_TextBlock_NoItemTips_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900020)
  end
end

function c_UMG_CharacterMotive_Main:OnGetMotiveList()
  self.motiveList = {}
  self.curSeleMotive = 0
  local allMotiveList = self.PlayerDetailDataModule:GetAllMotiveDataList()
  if not allMotiveList or 0 == #allMotiveList then
    self.WidgetBinding.EmptyMotive_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.EmptyMotive_TextBlock_NoItemTips_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900020)
    self.WidgetBinding.CanvasPanel_Content_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.FilterGroup_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  self.WidgetBinding.FilterGroup_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.CanvasPanel_Content_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.EmptyMotive_Visibility = UE.ESlateVisibility.Collapsed
  for _, v in pairs(allMotiveList) do
    self.motiveList[#self.motiveList + 1] = v
  end
  self:OnFilterMotiveList()
end

function c_UMG_CharacterMotive_Main:_CancelSortOutTick()
  if self._sort_out_tick_bind ~= nil then
    self.ParentSubModule:UnRegisterCoreTickDelegate(self._sort_out_tick_bind)
    self._sort_out_tick_bind = nil
  end
  self._sort_out_timer:Reset()
  self.WidgetBinding.UMG_Common_Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_CharacterMotive_Main:_OnSortOutEnd()
  self:_CancelSortOutTick()
end

function c_UMG_CharacterMotive_Main:_OnSortOutTick(delta_time)
  self._sort_out_timer:TickEvent(delta_time)
end

function c_UMG_CharacterMotive_Main:_SetSortPanelState(isShow, skipAnim)
  local sort_widget = self.WidgetBP.FilterGroup.WBP_Common_Sort
  local menu_group = self.WidgetBP.UMG_Common_Filter_Menu_Group
  if isShow then
    self:_CancelSortOutTick()
    if sort_widget then
      sort_widget:WBPSetActive(true)
    end
    self.WidgetBinding.UMG_Common_Filter_Menu_Group_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if menu_group and menu_group.Common_In then
      menu_group:PlayAnimation(menu_group.Common_In)
    end
    self.WidgetBP.UMG_Common_Filter_Menu_Group.List_Option:ResetAllItems()
  else
    if sort_widget then
      sort_widget:WBPSetActive(false)
    end
    if skipAnim then
      local anim_out = menu_group and menu_group.Common_Out
      if anim_out then
        menu_group:SetAnimationCurrentTime(anim_out, anim_out:GetEndTime())
      end
      self.WidgetBinding.UMG_Common_Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
    elseif menu_group and menu_group.Common_Out then
      local duration = menu_group.Common_Out:GetEndTime()
      menu_group:PlayAnimation(menu_group.Common_Out)
      self._sort_out_timer:Start(false, duration)
      self._sort_out_tick_bind = self.ParentSubModule:RegisterCoreTickDelegate(self, self._OnSortOutTick)
    else
      self.WidgetBinding.UMG_Common_Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
    end
  end
end

function c_UMG_CharacterMotive_Main:OnShowSortList()
  local SortData, SortIDList = self.ParentSubModule:OnGetSortData()
  if not SortData or not SortIDList then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Main:OnUnInitialize() SortData or SortIDList is nil")
  end
  self.SortData = SortData
  self.SortIDList = SortIDList
  self.SortIndex = self.SortIDList[1]
  if self.SortData[self.SortIndex].SortName then
    self:SetWidgetLuaBindingLocalizedText("FilterGroup_WBP_Common_Sort_Txt_Option_Text", self.SortData[self.SortIndex].SortName)
  end
  local OptionList = {}
  for _, SortData in pairs(self.SortData or {}) do
    if SortData and SortData.SortName then
      OptionList[#OptionList + 1] = {
        ID = SortData.ID,
        Name = SortData.SortName
      }
    end
  end
  if not self.FilterGroupController then
    return
  end
  self.FilterGroupController:SetShowData({
    OptionList = OptionList,
    SelectedID = self.SortIndex,
    SortOrder = self.SortOrder,
    bShowFilter = true,
    bFilterActive = false,
    bShowReverse = true,
    OnClickFilter = function()
      self:BindEvent_FilterGroup_WBP_Common_Filter_ButtonClickedEvent()
    end,
    OnFilterRuleChanged = function(Rule)
      self:OnFilterGroupRuleChanged(Rule)
    end
  })
end

function c_UMG_CharacterMotive_Main:OnFilterGroupRuleChanged(Rule)
  if type(Rule) ~= "table" then
    return
  end
  local SelectedID = Rule.SelectedID or self.SortIndex
  local SortOrder = Rule.SortOrder or self.SortOrder
  self.SortIndex = SelectedID
  self.SortOrder = SortOrder
  self:SortMotiveList()
end

function c_UMG_CharacterMotive_Main:OnFilterMotiveList()
  local curInstID = self.curCharacterData.inst_id
  local filterList = self.PlayerDetailDataModule:GetCharacterMotiveFilterMap(curInstID)
  if filterList then
    self.WidgetBP.FilterGroup.WBP_Common_Filter:WBPSetActive(true)
    local filterFunc = self.PlayerDetailDataModule:MakeCharacterMotiveDataFilter()
    local newMotiveList = {}
    local AllMotiveList = self.PlayerDetailDataModule:GetAllMotiveDataList() or {}
    for _, motiveData in pairs(AllMotiveList) do
      if filterFunc(curInstID, motiveData) then
        newMotiveList[#newMotiveList + 1] = motiveData
      end
    end
    self.motiveList = {}
    _SP.CopyTable(newMotiveList, self.motiveList)
  else
    self.motiveList = {}
    local AllMotiveList = self.PlayerDetailDataModule:GetAllMotiveDataList() or {}
    for _, motiveData in pairs(AllMotiveList) do
      self.motiveList[#self.motiveList + 1] = motiveData
    end
    self.WidgetBP.FilterGroup.WBP_Common_Filter:WBPSetActive(false)
  end
  if 0 == #self.motiveList then
    self.WidgetBP.UniFallView_Motive:ClearItems()
    self.WidgetBinding.EmptyMotive_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CanvasPanel_Content_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.EmptyMotive_TextBlock_NoItemTips_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900143)
    self.WidgetBinding.CanvasPanel_Content_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.CanvasPanel_Content_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.EmptyMotive_Visibility = UE.ESlateVisibility.Collapsed
    self.curSeleMotive = 0
    self:SortMotiveList()
  end
end

function c_UMG_CharacterMotive_Main:SortMotiveList()
  self.PlayerDetailDataModule:SetCharacterMotiveSortInfo(self.SortIndex - 1, self.SortOrder)
  if not self.curCharacterData or not self.curCharacterData.inst_id then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Main:SortMotiveList self.curCharacterData is nil")
    return
  end
  local curInstID = self.curCharacterData.inst_id
  local motiveSort = self.PlayerDetailDataModule:MakeCharacterMotiveDataSorter(curInstID)
  table.sort(self.motiveList, motiveSort)
  self.curSeleMotive = 0
  self:OnShowMotiveList()
  self.WidgetBP.UniFallView_Motive:SetScrollOffset(0)
end

function c_UMG_CharacterMotive_Main:OnShowMotiveList()
  local len = self.WidgetBP.UniFallView_Motive:GetEntryListNum()
  local dataLen = _SP.SPUtil.CountTableNum(self.motiveList)
  if len > 0 then
    self.WidgetBP.UniFallView_Motive:BP_ResetItems(dataLen)
  else
    self.WidgetBP.UniFallView_Motive:BP_SetListItems(dataLen)
  end
end

function c_UMG_CharacterMotive_Main:BindEvent_UniFallView_Motive_BP_OnEntryInitialized(i, Widget, EntryControllerID)
  i = i + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Main:OnMotiveEntryInitialized Widget is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Main:OnMotiveEntryInitialized EntryController is nil")
    return
  end
  local motiveData = self.motiveList[i]
  if not motiveData then
    _SP.Logger:LogError("c_UMG_CharacterMotive_Main:OnMotiveEntryInitialized motiveData is nil")
    return
  end
  if self.bindClick[i] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindClick[i])
    self.bindClick[i] = nil
  end
  self.bindClick[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickMotive, i, Widget)
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveData.Level
  EntryController:SetMotiveID(motiveData.UniqueID, Text, motiveData)
  if 1 == i and 0 == self.curSeleMotive or i == self.curSeleMotive then
    self:OnShowMotiveSele(i, Widget)
  else
    Widget:WBPSetSelect(false)
    Widget.Btn_ClickArea:SetIsEnabled(true)
  end
  _SP.UIManager:SetNavigationContextId(Widget, 2, false)
  Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Slot_CornerGroup:SetActiveByTag("CharacterMotive")
  local ItemWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  local LockState = motiveData.LockState
  if type(motiveData.LockState) == "number" then
    LockState = 1 == motiveData.LockState
  else
    LockState = motiveData.LockState
  end
  local isShowLock = LockState and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  ItemWidget.ItemState:SetVisibility(isShowLock)
  ItemWidget.ItemState:WBPSetActive(LockState)
  local MotiveIdentity = motiveData.Identity
  local Identity = self.ParentSubModule:OnGetIdentityData(MotiveIdentity)
  if Identity and Identity.IconPath then
    self.IconLoader:LoadIcon(Identity.IconPath, self, self.OnLoadIdentityIcon, i)
  end
  local Refine = motiveData.Refine or 1
  ItemWidget.Txt_Num:SetText(Refine)
  local InstID = motiveData.OwnerInstID
  if InstID and 0 ~= InstID then
    ItemWidget.OwenerHead:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local headIconName = self.PlayerDetailDataModule:GetCharacterHeadIcon(InstID)
    if headIconName then
      local headIconPath = headIconName
      self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadHeadIcon, i)
    end
  else
    ItemWidget.OwenerHead:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local isShowExtraBreak = motiveData:IsBreakSkinClaimed() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  ItemWidget.Img_CornerTag:SetVisibility(isShowExtraBreak)
end

function c_UMG_CharacterMotive_Main:BindEvent_UniFallView_Motive_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  Index = Index + 1
  if self.bindClick[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindClick[Index])
    self.bindClick[Index] = nil
  end
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Main:BindEvent_UniFallView_Motive_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_CharacterMotive_Main:BindEvent_UniFallView_Motive_BP_OnListInitFinished(Index, Widget, EntryControllerID)
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Main_Base:BindEvent_UniFallView_Motive_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_CharacterMotive_Main:OnLoadIdentityIcon(Image, Index)
  if not Image then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Main:OnLoadIdentityIcon Image is nil")
    return
  end
  local Widget = self.WidgetBP.UniFallView_Motive:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    local ItemWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
    ItemWidget.Img_CharacterTypeIcon:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterMotive_Main:OnLoadHeadIcon(Image, Index)
  if not Image then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Main:OnLoadIdentityIcon Image is nil")
    return
  end
  local Widget = self.WidgetBP.UniFallView_Motive:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    local ItemWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
    ItemWidget.Img_OwnerHead:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterMotive_Main:OnClickMotive(DelegateID, Index, Widget)
  self:OnShowMotiveSele(Index, Widget)
  self.WidgetBP.CharMotive_Info:PlayAnimation(self.WidgetBP.CharMotive_Info.Switch_In)
end

function c_UMG_CharacterMotive_Main:OnShowMotiveSele(i, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Main:OnShowMotiveSele Widget is nil")
    return
  end
  local MotiveData = self.motiveList[i]
  if not MotiveData or not MotiveData.UniqueID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Main:OnShowMotiveSele MotiveData is nil")
    return
  end
  local motiveUID = MotiveData.UniqueID
  Widget.Frame_Select:SetRenderOpacity(1)
  Widget:WBPSetSelect(true)
  Widget.Btn_ClickArea:SetIsEnabled(false)
  if self.curSeleMotive == i then
    _SP.Logger.Log("c_UMG_CharacterMotive_Main:OnShowMotiveSele same motive click")
    return
  end
  self:OnShowCurMotive(motiveUID)
  local lastWidget = self.WidgetBP.UniFallView_Motive:GetEntryWidgetFromItem(self.curSeleMotive - 1)
  if lastWidget then
    lastWidget:WBPSetSelect(false)
    lastWidget.Btn_ClickArea:SetIsEnabled(true)
  end
  self.curSeleMotive = i
  self.ParentSubModule:OnSetCurMotiveUID(motiveUID)
end

function c_UMG_CharacterMotive_Main:OnShowCurMotive(motiveUID)
  if not motiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Main:OnShowCurMotive MotiveUID is nil")
    return
  end
  if self.hasMotive then
    if self.curCharacterData and self.curCharacterData.motive_uniq_id == motiveUID then
      self.WidgetBinding.Btn_Switch_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900021)
    else
      self.WidgetBinding.Btn_Switch_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900016)
    end
  else
    self.WidgetBinding.Btn_Switch_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900105)
  end
  self:OnShowButtonState(motiveUID)
  local motiveData = self.PlayerDetailDataModule:GetMotiveData(motiveUID)
  if motiveData then
    local hasExtraBreak = motiveData:IsBreakSkinClaimed()
    local isShowSwitch = hasExtraBreak and motiveData.Rare ~= _SP.DataManager.DataEnumTypeConfig.ItemRare.Blue and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    self.WidgetBinding.HorizontalBox_235_Visibility = isShowSwitch
  end
  self.MotiveCard:SetMotiveUID(motiveUID)
  self.MotiveInfo:SetMotiveUID(motiveUID)
end

function c_UMG_CharacterMotive_Main:OnMotiveEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.bindClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindClick[Index])
    self.bindClick[Index] = nil
  end
end

function c_UMG_CharacterMotive_Main:OnShowButtonState(motiveUID)
  local motiveLevel = self.PlayerDetailDataModule:GetMotiveLevel(motiveUID)
  local curMotiveMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevel(motiveUID)
  local maxLevel = self.PlayerDetailDataModule:GetMotiveMaxLevel(motiveUID)
  local needBreak = motiveLevel == curMotiveMaxLevel and motiveLevel < maxLevel
  local buttonDeepText = needBreak and 1010900079 or 1010900018
  self.WidgetBinding.Btn_Deepen_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(buttonDeepText)
end

function c_UMG_CharacterMotive_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:SwitchLastFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Motive)
  return true
end

function c_UMG_CharacterMotive_Main:OnHidden()
  local CurWidget = self.WidgetBP.UniFallView_Motive:GetEntryWidgetFromItem(self.curSeleMotive - 1)
  if CurWidget then
    CurWidget.Btn_ClickArea:SetIsEnabled(true)
  end
  self:_CancelSortOutTick()
  local sort_widget = self.WidgetBP.FilterGroup.WBP_Common_Sort
  if sort_widget then
    sort_widget:WBPSetActive(false)
  end
  if self.MotiveCard then
    self.MotiveCard:OnDestroy()
    self.MotiveCard = nil
  end
  if self.ShowItemBPDelegateList and _SP.SPUtil.CountTableNum(self.ShowItemBPDelegateList) > 0 then
    for k, v in pairs(self.ShowItemBPDelegateList) do
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
    end
    self.ShowItemBPDelegateList = {}
  end
  if self.bindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
    self.bindMotiveLocked = nil
  end
  for _, v in pairs(self.btnSortBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  if self.motiveDataChanged then
    self.PlayerDetailDataModule:UnRegisterOnCharacterEquippedMotiveChange(self.motiveDataChanged)
    self.motiveDataChanged = nil
  end
  self.btnSortBinds = {}
  for _, v in pairs(self.checkBoxSortBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.checkBoxSortBinds = {}
  for _, v in pairs(self.bindClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.bindClick = {}
  if self.bindMotive then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMotive)
    self.bindMotive = nil
  end
  if self.bindReMotive then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindReMotive)
    self.bindReMotive = nil
  end
  if self.bindInitSort then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitSort)
    self.bindInitSort = nil
  end
  if self.bindShowFilter then
    self.ParentSubModule:UnRegisterShowFilterMotiveDelegate(self.bindShowFilter)
    self.bindShowFilter = nil
  end
  self.WidgetBP.UniFallView_Motive:ClearItems()
  if self.MotiveInfo then
    self.MotiveInfo:OnDestroy()
    self.MotiveInfo = nil
  end
  if self.MotiveInfoCompare then
    self.MotiveInfoCompare:OnDestroy()
    self.MotiveInfoCompare = nil
  end
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
  if self.curCharacterData and self.curCharacterData.inst_id then
    self.PlayerDetailDataModule:SetCharacterMotiveFilterMap(self.curCharacterData.inst_id, {})
  end
end

function c_UMG_CharacterMotive_Main:BindEvent_Btn_Deepen_ButtonClickedEvent()
  self.curSeleMotive = 0 == self.curSeleMotive and 1 or self.curSeleMotive
  if not self.motiveList[self.curSeleMotive] then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Main:BindEvent_Btn_Deepen_ButtonClickedEvent motiveList is nil")
    return
  end
  local isSwitchFunction = self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveLevelUp, self.motiveList[self.curSeleMotive].UniqueID)
  if not isSwitchFunction then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive:BindEvent_Btn_Switch_ButtonClickedEvent Can't SwitchFunction MotiveSelect")
  end
end

function c_UMG_CharacterMotive_Main:BindEvent_Btn_SwitchCard_Btn_Click_OnClicked()
  self.curSeleMotive = 0 == self.curSeleMotive and 1 or self.curSeleMotive
  if not self.motiveList[self.curSeleMotive] then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Main:BindEvent_Btn_SwitchCard_Btn_Click_OnClicked motiveList is nil")
    return
  end
  local MotiveData = self.PlayerDetailDataModule:GetMotiveData(self.motiveList[self.curSeleMotive].UniqueID)
  if not MotiveData then
    _SP.Logger.LogError("c_UMG_CharacterMotive:BindEvent_Btn_SwitchCard_Btn_Click_OnClicked(): MotiveData is nil")
    return
  end
  local isSkin = MotiveData:IsSkinApplying()
  local skinID = isSkin and 0 or self.ParentSubModule:OnGetMotiveSkinID(MotiveData.ID)
  self.ParentSubModule:EnterChangeSkinFlow(self, self.motiveList[self.curSeleMotive].UniqueID, skinID)
end

function c_UMG_CharacterMotive_Main:PlayChangeMotiveCardAnim(MotiveID)
  self.MotiveCard:OnMotiveSkinChanged(MotiveID, false)
end

function c_UMG_CharacterMotive_Main:BindEvent_Btn_Switch_ButtonClickedEvent()
  self.curSeleMotive = 0 == self.curSeleMotive and 1 or self.curSeleMotive
  local curMotiveData = self.motiveList[self.curSeleMotive]
  if not curMotiveData then
    return
  end
  if self.curCharacterData and self.curCharacterData.motive_uniq_id == curMotiveData.UniqueID then
    self.PlayerDetailDataModule:Request_MotiveUnEquip(self.curCharacterData.inst_id)
  else
    self:OnMotiveMotiveHasOwner(curMotiveData)
  end
  self.WidgetBP.UniFallView_Motive:SetScrollOffset(0)
end

function c_UMG_CharacterMotive_Main:OnMotiveMotiveHasOwner(curMotiveData)
  local instID = self.curCharacterData.inst_id
  if not curMotiveData.OwnerInstID or 0 == curMotiveData.OwnerInstID then
    self.PlayerDetailDataModule:Request_MotiveEquip(curMotiveData.UniqueID, instID)
  elseif self:GetOtherSubModule("Popup") then
    local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
    local args = {}
    local characterID = self.PlayerDetailDataModule:GetCharacterIDByInstID(curMotiveData.OwnerInstID)
    local characterName = ""
    if characterID == self.PlayerDetailDataModule:GetCurrentMainCharacterID() then
      local player_info = _SP.NetWork:GetPlayerInfo()
      characterName = nil ~= player_info and player_info.role_name or nil
    else
      characterName = self.PlayerDetailDataModule:GetCharacterNameFromTable(characterID)
    end
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1000200005), characterName)
    args.confirmCallBack = self.OnMotiveMotive
    args.cancelCallBack = self.OnClickCancel
    args.luaObject = self
    args.dates = {
      characterID = curMotiveData.OwnerInstID,
      motiveUID = nil,
      curCharacterID = instID,
      curMotiveBindID = curMotiveData.UniqueID and curMotiveData.UniqueID or nil
    }
    if popup then
      popup:OnOpenDialog(args)
    end
  end
end

function c_UMG_CharacterMotive_Main:OnMotiveMotive(dates)
  if self.PlayerDetailDataModule and dates.curCharacterID and dates.curMotiveBindID then
    self.PlayerDetailDataModule:Request_MotiveEquip(dates.curMotiveBindID, dates.curCharacterID)
  end
end

function c_UMG_CharacterMotive_Main:OnClickCancel()
end

function c_UMG_CharacterMotive_Main:BindEvent_Btn_Compare_ButtonClickedEvent()
  self.isShowCompare = not self.isShowCompare
  self.WidgetBP.Btn_Compare:WBPSetActive(self.isShowCompare)
  if self.isShowCompare then
    self.MotiveInfoCompare:SetCompareVis(true)
  end
  local Animation = self.isShowCompare and "Compare_In" or "Compare_Out"
  self:PlayAnimation(Animation)
end

function c_UMG_CharacterMotive_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:SwitchLastFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Motive)
end

function c_UMG_CharacterMotive_Main:BindEvent_FilterGroup_WBP_Common_Filter_ButtonClickedEvent()
  local curInstID = self.curCharacterData.inst_id
  local ParamData = {
    CurInstID = curInstID,
    IsBag = false,
    LuaObject = self,
    Function = self.OnFilterMotiveList
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("MotiveFilterUI", ParamData)
end

function c_UMG_CharacterMotive_Main:BindEvent_FilterGroup_WBP_Common_Sort_ButtonClickedEvent()
  self.isShowSort = not self.isShowSort
  self:_SetSortPanelState(self.isShowSort)
  if self.isShowSort then
    _SP.UIManager:SwitchFocus(self.WidgetBP.UMG_Common_Filter_Menu_Group)
  end
end

function c_UMG_CharacterMotive_Main:BindEvent_FilterGroup_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  self.SortOrder = self.SortOrder % 2 + 1
  self.WidgetBP.FilterGroup.WBP_Common_Reverse_Cell:WBPSetState(self.SortOrder - 1)
  self:SortMotiveList()
  self.WidgetBP.UniFallView_Motive:SetScrollOffset(0)
end

function c_UMG_CharacterMotive_Main:Compare_Out_OnAnimationEnd()
  if self.MotiveInfoCompare ~= nil then
    self.MotiveInfoCompare:SetCompareVis(self.isShowCompare)
  end
end

function c_UMG_CharacterMotive_Main:OnInputDeviceChanged(DeviceType)
  self.DeviceType = DeviceType
  if 1 == DeviceType then
    self.WidgetBinding.CharMotive_Info_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CharMotive_CompareInfo_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
  elseif 2 == DeviceType then
    self.WidgetBinding.CharMotive_Info_UMG_InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CharMotive_CompareInfo_UMG_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
  elseif 3 == DeviceType then
  end
end

return c_UMG_CharacterMotive_Main
