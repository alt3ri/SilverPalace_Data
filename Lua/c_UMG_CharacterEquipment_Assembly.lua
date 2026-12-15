local c_UMG_CharacterEquipment_Assembly = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")
local PLAY_ANIM_TYPE = {
  NoPlayAnim = 0,
  PlayAnimSwitch = 1,
  PlayAnimAssembly = 2
}

function c_UMG_CharacterEquipment_Assembly:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CompareVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnEnhance_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnChange_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NoEquipTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NoEquipVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FilterVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NoEquipOnVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NoEquipOnText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SortListVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SortOptionText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BaseEquipCompareVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CoreEquipCompareVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BaseEquipInfoVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CoreEquipInfoVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnEnhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharacterEquipment_Exhibit_Image_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharacterEquipment_Exhibit_Txt_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Tab_Primary_PC_Key_Console_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Tab_Primary_PC_Key_Console_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BaseEquip_Info_CharEquip_BasicInfo_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreEquip_Info_CharEquip_BasicInfo_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnChange_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnEnhance_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FilterGroup_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Unfold_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.EquipDataList = {}
  self.CurSeleEquip = 0
  self.BindEquipClick = {}
  self.BindTapClick = {}
  self.EquipmentFilterContext = {}
  self.IsMainEquip = false
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CEDataSystem = self.ParentSubModule:GetSubModuleSystem("CEData")
  self.IsShowCompare = false
  self.CurSort = 1
  self.FilterGroupController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.FilterGroup)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_LimitedText_Text_Limited_Text", 1011910061)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CoreEquip_Compare.CharEquip_BasicInfo, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.BaseEquip_Compare.CharEquip_BasicInfo, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CoreEquip_Info.CharEquip_BasicInfo, 2, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.BaseEquip_Info.CharEquip_BasicInfo, 2, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.BtnChange, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.BtnEnhance, 1, false)
end

function c_UMG_CharacterEquipment_Assembly:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:OnUnInitializeEntryList()
end

function c_UMG_CharacterEquipment_Assembly:OnShow()
  self.EquipChangedEvent = self.CEDataSystem:RegisterEquipmentChangedDelegate(self, self.OnEquipDataListChangeEvent)
  self.OnEquipWear = self.PlayerDetailDataModule:RegisterEquipmentWearDelegate(self, self.OnEquipWearEvent)
  self.OnEquipUnWear = self.PlayerDetailDataModule:RegisterEquipmentUnWearDelegate(self, self.OnEquipUnWearEvent)
  if self.bindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.bindEquipLocked)
    self.bindEquipLocked = nil
  end
  self.bindEquipLocked = self.PlayerDetailDataModule:RegisterEquipmentLockDelegate(self, self.OnShowLocked)
  self.CurInstID = self:GetCurrentCharacterInstID()
  self.CurCharacterLevel = self.PlayerDetailDataModule:GetCharacterLevel(self.CurInstID) or 0
  self.EquipTab = self.WidgetBP.UMG_Common_Tab_Primary_PC
  if not self.EquipTab then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_Assembly:OnShow UMG_Common_Tab_Primary_PC/EquipTab is nil ")
    return
  end
  self.EquipmentSlotTable = self.PlayerDetailDataModule:GetEquipmentSlotTable()
  if nil == self.EquipmentSlotTable then
    _SP.Logger.LogWarn("s_CSM_PDD_EquipmentData:GetClientSlotTable: EquipmentSlotTable not found")
    return
  end
  local CurEquipSlot = self.CEDataSystem and self.CEDataSystem:OnGetCurEquipSlot()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    local params = training_module:GetCurrentTrainingParams()
    CurEquipSlot = params and params.CurSlot or 1
  end
  if 5 == CurEquipSlot then
    self.WidgetBP.CoreEquip_Info:PlayAnimation(self.WidgetBP.CoreEquip_Info.Animation_In)
  else
    self.WidgetBP.BaseEquip_Info:PlayAnimation(self.WidgetBP.BaseEquip_Info.Animation_In)
  end
  self.CurOrder = _SP.DataManager.DataEnumTypeConfig.EquipmentSortOrder.Descending
  self:InitRightCompareInfo()
  self.IsEquipEnchant = self.PlayerDetailDataModule:IsMainEquipmentEnchantFunctionUnlocked()
  self:InitTopAndTabInfo()
  self:OnShowAllEquipList()
  self:InitShowCommonText()
end

function c_UMG_CharacterEquipment_Assembly:OnHidden()
  self.PlayerDetailDataModule:SetEquipmentFilterContext(nil)
  if self.EquipChangedEvent then
    self.CEDataSystem:UnRegisterEquipmentChangedDelegate(self.EquipChangedEvent)
    self.EquipChangedEvent = nil
  end
  if self.OnEquipWear then
    self.PlayerDetailDataModule:UnRegisterEquipmentWearDelegate(self.OnEquipWear)
    self.OnEquipWear = nil
  end
  if self.OnEquipUnWear then
    self.PlayerDetailDataModule:UnRegisterEquipmentUnWearDelegate(self.OnEquipUnWear)
    self.OnEquipUnWear = nil
  end
  if self.EquipSlotListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EquipSlotListInitHandle)
    self.EquipSlotListInitHandle = nil
  end
  if self.bindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.bindEquipLocked)
    self.bindEquipLocked = nil
  end
  self.WidgetBP.UniFallView_Equipment:ClearItems()
  if self.bindSort then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSort)
    self.bindSort = nil
  end
  for _, v in pairs(self.BindEquipClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindEquipClick = {}
  for _, v in pairs(self.BindTapClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindTapClick = {}
  self.IsShowCompare = false
  if self.MainEquipInfo then
    self.MainEquipInfo:OnDestroy()
    self.MainEquipInfo = nil
  end
  if self.EquipInfo then
    self.EquipInfo:OnDestroy()
    self.EquipInfo = nil
  end
  if self.MainEquipCompare then
    self.MainEquipCompare:OnDestroy()
    self.MainEquipCompare = nil
  end
  if self.EquipCompare then
    self.EquipCompare:OnDestroy()
    self.EquipCompare = nil
  end
  self:OnUnInitializeEntryList()
end

function c_UMG_CharacterEquipment_Assembly:InitRightCompareInfo()
  self.WidgetBP.Btn_Compare:WBPSetActive(false)
  local Widget = self.WidgetBP.Overlay_Unfold
  if Widget then
    Widget:SetRenderTranslation(UE.FVector2D(300, 0))
    Widget:SetRenderOpacity(0)
  end
end

function c_UMG_CharacterEquipment_Assembly:InitTopAndTabInfo()
  self:OnShowTitle()
  self:OnShowTab()
end

function c_UMG_CharacterEquipment_Assembly:OnShowTitle()
  local training_module = self:GetTrainingModule()
  if not training_module then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_Assembly:OnShowTitle TrainingModule is nil ")
    return
  end
  local training_func_cfg = training_module:GetCurrentTrainingFuncConfig()
  if nil == training_func_cfg then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
    return
  end
  if nil ~= training_func_cfg.Title then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", training_func_cfg.Title)
  else
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Assembly:OnShowTitle: Title not found in C_CharacterTrainingFuncTable at row with ID = %s", tostring(training_func_cfg.ID))
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
  end
end

function c_UMG_CharacterEquipment_Assembly:_OnTitleIconLoaded(icon_texture)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture", icon_texture)
end

function c_UMG_CharacterEquipment_Assembly:OnShowTab()
  self.TopTabController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.EquipTab)
  if not self.TopTabController then
    return
  end
  local IconList = {}
  for _, Value in pairs(self.EquipmentSlotTable or {}) do
    IconList[#IconList + 1] = Value.Icon
  end
  self.TopTabController:FormatView({
    IconPathList = IconList,
    SelectIndex = self.CEDataSystem:OnGetCurEquipSlot() or 1,
    OnTabSelected = function(Index)
      self:OnTopTabSelected(Index)
    end
  })
end

function c_UMG_CharacterEquipment_Assembly:OnTopTabSelected(Index)
  self:UpdateTabClickContext(Index)
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:SetCurrentTrainingParams({CurSlot = Index})
  end
end

function c_UMG_CharacterEquipment_Assembly:UpdateTabClickContext(Index)
  if not self.CEDataSystem then
    return
  end
  local IsCore = 5 == Index
  if IsCore then
    self.RefineMax = self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax()
    self.IsEquipRefine = self.PlayerDetailDataModule:IsMainEquipmentRefineFunctionUnlocked()
  else
    self.RefineMax = self.PlayerDetailDataModule:GetSubEquipmentRefineLevelMax()
    self.IsEquipRefine = self.PlayerDetailDataModule:IsSubEquipmentRefineFunctionUnlocked()
  end
  local CanEnhance = not self.IsEquipRefine and self.IsEquipEnchant and IsCore
  self.WidgetBinding.BtnEnhance_Visibility = CanEnhance and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local OldSlot = self.CEDataSystem:OnGetCurEquipSlot()
  self.CEDataSystem:OnSetCurEquipSlot(Index)
  if OldSlot ~= Index then
    self.EquipTab.List_Tab:BP_SetSelectedItem(Index - 1)
  end
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.MultiLanguageManager:GetLanguageTransData(self.EquipmentSlotTable[Index].Name)
  self:InitSortList()
end

function c_UMG_CharacterEquipment_Assembly:InitShowCommonText()
  self.WidgetBinding.BtnEnhance_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900007)
  self.WidgetBinding.NoEquipOnText = _SP.MultiLanguageManager:GetLanguageTransData(1010700012)
  self.WidgetBinding.UMGCompareEquip = _SP.MultiLanguageManager:GetLanguageTransData(1011900043)
  self.WidgetBinding.UMGCollapseEquip = _SP.MultiLanguageManager:GetLanguageTransData(1011900044)
end

function c_UMG_CharacterEquipment_Assembly:UpdateEquipListVis(bHideFilter)
  local IsEmpty = not self.EquipDataList or 0 == _SP.SPUtil.CountTableNum(self.EquipDataList)
  if IsEmpty then
    self.WidgetBinding.EquipVis = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.NoEquipVis = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.NoEquipTips = _SP.MultiLanguageManager:GetLanguageTransData(1010700012)
    if bHideFilter then
      self.WidgetBinding.FilterVis = UE.ESlateVisibility.Collapsed
    end
    return false
  end
  self.WidgetBinding.FilterVis = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.EquipVis = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.NoEquipVis = UE.ESlateVisibility.Collapsed
  return true
end

function c_UMG_CharacterEquipment_Assembly:OnEquipWearEvent()
  self.PlayAnimationType = PLAY_ANIM_TYPE.PlayAnimAssembly
  self:OnShowAllEquipList()
end

function c_UMG_CharacterEquipment_Assembly:OnEquipUnWearEvent()
  self.PlayAnimationType = PLAY_ANIM_TYPE.PlayAnimSwitch
  self:OnShowAllEquipList()
end

function c_UMG_CharacterEquipment_Assembly:OnEquipDataListChangeEvent(CurEquipSlot)
  if CurEquipSlot then
    self.PlayAnimationType = PLAY_ANIM_TYPE.PlayAnimSwitch
  else
    self.PlayAnimationType = PLAY_ANIM_TYPE.NoPlayAnim
  end
  self:OnShowAllEquipList()
end

function c_UMG_CharacterEquipment_Assembly:OnShowAllEquipList()
  self.CurSeleEquip = 0
  self.EquipDataList = self.CEDataSystem:OnGetEquipListBySlot(self.CEDataSystem:OnGetCurEquipSlot())
  if not self:UpdateEquipListVis(true) then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
    return
  end
  self:UpdateCompareEquipInfo()
  self:UpdateEquipListByFilterAndSort()
end

function c_UMG_CharacterEquipment_Assembly:UpdateCompareEquipInfo()
  self.HasEquip = false
  self.CurSlotEquipData = nil
  self.CurSeleEquip = 0
  local CharacterEquipData = self.PlayerDetailDataModule:GetCharacterEquipmentData(self.CurInstID)
  if not CharacterEquipData then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_Assembly:UpdateCompareEquipInfo CharacterEquipData is nil ")
    return
  end
  local CurSlot = self.CEDataSystem:OnGetCurEquipSlot() or 1
  local HasEquip = CharacterEquipData:HasEquipmentInSlot(CurSlot)
  local CurSlotEquipData = CharacterEquipData:GetEquipmentInSlot(CurSlot)
  if HasEquip and CurSlotEquipData then
    self.CurSlotEquipData = CurSlotEquipData
    self.HasEquip = true
    local IsShowCollapse = not self.IsShowCompare and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
    local IsMainEquipment = CurSlotEquipData.IsMainEquipment
    if IsMainEquipment then
      if not self.MainEquipCompare then
        self.MainEquipCompare = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.EquipInfoClass).New()
      end
      self.MainEquipCompare:OnShow(self.ParentSubModule, self.WidgetBP.CoreEquip_Compare, "CoreEquip_Compare")
      self.MainEquipCompare:SetEquipUID(CurSlotEquipData.UID, true)
      self.WidgetBinding.CoreEquipCompareVis = IsShowCollapse
      self.WidgetBinding.BaseEquipCompareVis = UE.ESlateVisibility.Collapsed
    else
      if not self.EquipCompare then
        self.EquipCompare = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.EquipInfoClass).New()
      end
      self.EquipCompare:OnShow(self.ParentSubModule, self.WidgetBP.BaseEquip_Compare, "BaseEquip_Compare")
      self.EquipCompare:SetEquipUID(CurSlotEquipData.UID, true)
      self.WidgetBinding.BaseEquipCompareVis = IsShowCollapse
      self.WidgetBinding.CoreEquipCompareVis = UE.ESlateVisibility.Collapsed
    end
    self.WidgetBinding.NoEquipOnVis = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.NoEquipOnVis = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.BaseEquipCompareVis = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CoreEquipCompareVis = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_CharacterEquipment_Assembly:InitSortList()
  if not self.FilterGroupController then
    return
  end
  local CurSlot = self.CEDataSystem:OnGetCurEquipSlot()
  local IsMain = 5 == CurSlot
  self.EquipSortList = self.CEDataSystem:OnGetEquipSortRule(IsMain)
  self.CurSort = self.CEDataSystem:OnGetEquipSortID(IsMain)
  self.FilterGroupController:SetShowData({
    OptionList = self.EquipSortList,
    SelectedID = self.CurSort,
    SortOrder = self.CurOrder,
    bShowFilter = true,
    bShowReverse = true,
    bFilterActive = false,
    OnClickFilter = function()
      self:FilterGroup_WBP_Common_Filter_ButtonClickedEvent()
    end,
    OnFilterRuleChanged = function(Rule)
      self:OnFilterGroupRuleChanged(Rule)
    end
  })
  self.FilterGroupController.WidgetBP.WBP_Common_Filter:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterEquipment_Assembly:OnFilterGroupRuleChanged(Rule)
  if type(Rule) ~= "table" then
    return
  end
  self.CurSeleEquip = 0
  self.CurSort = Rule.SelectedID or self.CurSort
  local CurSlot = self.CEDataSystem:OnGetCurEquipSlot()
  local IsMain = 5 == CurSlot
  self.CEDataSystem:OnSetEquipSortID(IsMain, self.CurSort)
  self.CurOrder = Rule.SortOrder or self.CurOrder or _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending
  self:ReportEquipmentSort()
  self:UpdateEquipListByFilterAndSort()
end

function c_UMG_CharacterEquipment_Assembly:FilterGroup_WBP_Common_Filter_ButtonClickedEvent()
  local MainEquipOrNot = 5 == self.CEDataSystem:OnGetCurEquipSlot() and "MainEquipmentFilterUI" or "EquipmentFilterUI"
  local EquipIndex = 5 == self.CEDataSystem:OnGetCurEquipSlot() and 1 or 2
  local EquipList = self.CEDataSystem:OnGetEquipListBySlot(self.CEDataSystem:OnGetCurEquipSlot())
  local ParamData = {
    EquipmentFilterContext = self.EquipmentFilterContext[EquipIndex] and self.EquipmentFilterContext[EquipIndex][1],
    EquipmentDataList = EquipList,
    LuaFunctionName = "UpdateEquipListByFilterAndSort",
    LuaObject = self,
    CurSlot = self.CEDataSystem:OnGetCurEquipSlot()
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation(MainEquipOrNot, ParamData)
end

function c_UMG_CharacterEquipment_Assembly:UpdateEquipListByFilterAndSort(EquipDataList, EquipmentFilterContext, IsSave, IsDefault)
  if IsSave then
    return
  end
  local CurSlot = self.CEDataSystem:OnGetCurEquipSlot()
  local EquipIndex = 5 == CurSlot and 1 or 2
  local EquipList = self.CEDataSystem:OnGetEquipListBySlot(CurSlot) or {}
  if EquipmentFilterContext then
    self.CurSeleEquip = 0
    if nil ~= IsDefault then
      self.WidgetBP.FilterGroup.WBP_Common_Filter:WBPSetActive(not IsDefault)
      self.EquipmentFilterContext[EquipIndex] = {
        EquipmentFilterContext,
        not IsDefault
      }
    end
    self:ReportEquipmentFilter(EquipmentFilterContext)
    self.EquipDataList = self.PlayerDetailDataModule:FilterEquipmentData(EquipmentFilterContext, EquipList)
  else
    local IsFilter = false
    if self.EquipmentFilterContext[EquipIndex] and self.EquipmentFilterContext[EquipIndex][1] then
      self.EquipDataList = self.PlayerDetailDataModule:FilterEquipmentData(self.EquipmentFilterContext[EquipIndex][1], EquipList)
      IsFilter = self.EquipmentFilterContext[EquipIndex][2]
    else
      self.EquipDataList = EquipList
    end
    self.WidgetBP.FilterGroup.WBP_Common_Filter:WBPSetActive(IsFilter)
  end
  local EquipDataNum = _SP.SPUtil.CountTableNum(self.EquipDataList)
  if EquipDataNum > 1 then
    local SortType = self.EquipSortList[self.CurSort].ItemFilterSortType
    if SortType == _SP.DataManager.DataEnumTypeConfig.ItemFilterSortType.Default then
      self:DoDefaultSort()
    else
      local CharacterEquipmentSorterContext = self.PlayerDetailDataModule:GetEquipItemDataSorterContexByRule(SortType, self.CurOrder)
      if CharacterEquipmentSorterContext then
        CharacterEquipmentSorterContext.character_inst_id = self.CurInstID
        self.PlayerDetailDataModule:SortEquipmentData(CharacterEquipmentSorterContext, self.EquipDataList)
      end
    end
  end
  self:UpdateEquipList()
end

function c_UMG_CharacterEquipment_Assembly:DoDefaultSort()
  local CurRoleID = self.CurInstID or 0
  local IsAsc = self.CurOrder == _SP.DataManager.DataEnumTypeConfig.EquipmentSortOrder.Ascending
  local level = self.CurCharacterLevel or 0
  table.sort(self.EquipDataList, function(a, b)
    local ACanEquip = a.Level <= level
    local BCanEquip = b.Level <= level
    if ACanEquip ~= BCanEquip then
      return ACanEquip
    end
    local AEquiped = a.OwnerUID == CurRoleID
    local BEquiped = b.OwnerUID == CurRoleID
    if AEquiped ~= BEquiped then
      return AEquiped
    end
    if a.Rare ~= b.Rare then
      if IsAsc then
        return a.Rare < b.Rare
      else
        return a.Rare > b.Rare
      end
    end
    if a.Level ~= b.Level then
      if IsAsc then
        return a.Level < b.Level
      else
        return a.Level > b.Level
      end
    end
    if a.TID ~= b.TID then
      if IsAsc then
        return a.TID < b.TID
      else
        return a.TID > b.TID
      end
    end
    if IsAsc then
      return (a.UID or 0) < (b.UID or 0)
    else
      return (a.UID or 0) > (b.UID or 0)
    end
  end)
end

function c_UMG_CharacterEquipment_Assembly:UpdateEquipList()
  self.WidgetBP.UniFallView_Equipment:ClearItems()
  if not self:UpdateEquipListVis() then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
    return
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  self.CurSeleEquip = self.CurSeleEquip > 0 and self.CurSeleEquip or 1
  local EquipDataLen = _SP.SPUtil.CountTableNum(self.EquipDataList)
  self.WidgetBP.UniFallView_Equipment:BP_ResetItems(EquipDataLen)
  if 1 == self.CurSeleEquip then
    self.WidgetBP.UniFallView_Equipment:SetScrollOffset(0)
  end
  self:OnShowEquipSele(self.CurSeleEquip)
  self.WidgetBP.UniFallView_Equipment:BP_SetSelectedItem(self.CurSeleEquip - 1)
end

function c_UMG_CharacterEquipment_Assembly:BindEvent_UniFallView_Equipment_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Assembly:BindEvent_UniFallView_Equipment_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Assembly:BindEvent_UniFallView_Equipment_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  local EquipData = self.EquipDataList[LuaIndex]
  if not EquipData then
    return
  end
  local EquipDataLevel = EquipData.Level
  EntryController:InitView()
  EntryController:SetItemID(EquipData.TID, EquipData.IsMainEquipment and 1 or "Lv." .. EquipDataLevel)
  local IsBan = EquipDataLevel > self.CurCharacterLevel
  EntryController:SetTag_Slot_State(IsBan and "Ban" or "None")
  local EquipLocked = EquipData.LockState
  local OwnerUID = EquipData.OwnerUID or 0
  local OwnerIcon = self.PlayerDetailDataModule:GetCharacterHeadIcon(OwnerUID)
  if self.IsEquipRefine then
    local EquipSubAttr = EquipData.SubAttributes or {}
    local AttrNum = _SP.SPUtil.CountTableNum(EquipSubAttr)
    local RefineLv = 0
    local RefineMax = self.RefineMax * AttrNum
    for i = 1, AttrNum do
      RefineLv = RefineLv + EquipData:GetRefineLevel(i)
    end
    EntryController:SetTag_Slot_CornerGroup("CharacterCoreEquipment", EquipLocked, OwnerIcon, RefineLv, RefineMax)
  else
    EntryController:SetTag_Slot_CornerGroup("CharacterCoreEquipment", EquipLocked, OwnerIcon)
  end
  Widget:WBPSetSelect(self.CurSeleEquip == LuaIndex)
  if self.BindEquipClick[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindEquipClick[LuaIndex])
    self.BindEquipClick[LuaIndex] = nil
  end
  self.BindEquipClick[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnEquipClicked, LuaIndex)
end

function c_UMG_CharacterEquipment_Assembly:BindEvent_UniFallView_Equipment_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  Index = Index + 1
  if self.BindEquipClick[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindEquipClick[Index])
    self.BindEquipClick[Index] = nil
  end
end

function c_UMG_CharacterEquipment_Assembly:BindEvent_UniFallView_Equipment_BP_OnListInitFinished()
  if self.CurSeleEquip > 0 then
    self.WidgetBP.UniFallView_Equipment:BP_SetSelectedItem(self.CurSeleEquip - 1)
  end
end

function c_UMG_CharacterEquipment_Assembly:OnUnInitializeEntryList()
  local SortList = self.WidgetBP.UniFallView_Equipment
  if not SortList then
    return
  end
  local num = SortList:GetListItems()
  for i = 1, num do
    local Widget = SortList:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:BindEvent_UniFallView_Equipment_BP_OnEntryReleased(i - 1, Widget)
    end
  end
end

function c_UMG_CharacterEquipment_Assembly:OnEquipClicked(DeleID, LuaIndex)
  if self.CurSeleEquip == LuaIndex then
    return
  end
  self.PlayAnimationType = PLAY_ANIM_TYPE.PlayAnimSwitch
  local LastWidget = self.WidgetBP.UniFallView_Equipment:GetEntryWidgetFromItem(self.CurSeleEquip - 1)
  if LastWidget then
    LastWidget:WBPSetSelect(false)
  end
  self.CurSeleEquip = LuaIndex
  local Widget = self.WidgetBP.UniFallView_Equipment:GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    Widget:WBPSetSelect(true)
  end
  self.WidgetBP.UniFallView_Equipment:BP_SetSelectedItem(LuaIndex - 1)
  self:OnShowEquipSele(LuaIndex)
end

function c_UMG_CharacterEquipment_Assembly:OnShowEquipSele(LuaIndex)
  local EquipData = self.EquipDataList[LuaIndex]
  if not EquipData or not EquipData.UID then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Assembly:OnEquipClicked EquipData is nil")
    return
  end
  local ButtonTextID
  if not self.HasEquip then
    ButtonTextID = 1011900002
  elseif self.CurSlotEquipData and self.CurSlotEquipData.UID == EquipData.UID then
    ButtonTextID = 1011900003
  else
    ButtonTextID = 1011900001
  end
  self.WidgetBinding.BtnChange_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(ButtonTextID)
  self.CEDataSystem:SetSelectEquipmentUid(EquipData.UID)
  self:OnShowCurEquip(EquipData)
  self:SetWidgetLuaBindingValue("SW_Btn_ActiveWidgetIndex", EquipData.Level <= self.CurCharacterLevel and 0 or 1)
end

function c_UMG_CharacterEquipment_Assembly:OnShowCurEquip(EquipData)
  local IconPath = EquipData:GetIconPath()
  if IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadEquipIcon)
  end
  local IsMainEquip = EquipData.IsMainEquipment
  self.WidgetBinding.CharacterEquipment_Exhibit_Txt_Level_Text = ""
  local EquipInfoWidget
  if IsMainEquip then
    self.WidgetBinding.BaseEquipInfoVis = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CoreEquipInfoVis = UE.ESlateVisibility.SelfHitTestInvisible
    if not self.MainEquipInfo then
      self.MainEquipInfo = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.EquipInfoClass).New()
    end
    EquipInfoWidget = self.WidgetBP.CoreEquip_Info
    self.MainEquipInfo:OnShow(self.ParentSubModule, EquipInfoWidget, "CoreEquip_Info")
    self.MainEquipInfo:SetEquipUID(EquipData.UID)
  else
    self.WidgetBinding.BaseEquipInfoVis = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CoreEquipInfoVis = UE.ESlateVisibility.Collapsed
    if not self.EquipInfo then
      self.EquipInfo = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.EquipInfoClass).New()
    end
    EquipInfoWidget = self.WidgetBP.BaseEquip_Info
    self.EquipInfo:OnShow(self.ParentSubModule, EquipInfoWidget, "BaseEquip_Info")
    self.EquipInfo:SetEquipUID(EquipData.UID)
  end
  local CanPlayAnimation = self.PlayAnimationType ~= PLAY_ANIM_TYPE.NoPlayAnim
  if CanPlayAnimation then
    EquipInfoWidget:PlayAnimation(EquipInfoWidget.Switch_In)
  end
  if self.PlayAnimationType == PLAY_ANIM_TYPE.PlayAnimSwitch then
    self.WidgetBP.CharacterEquipment_Exhibit:PlayAnimation(self.WidgetBP.CharacterEquipment_Exhibit.Switch_In)
  elseif self.PlayAnimationType == PLAY_ANIM_TYPE.PlayAnimAssembly then
    self.WidgetBP.CharacterEquipment_Exhibit:PlayAnimation(self.WidgetBP.CharacterEquipment_Exhibit.Anim_Assembly)
  end
end

function c_UMG_CharacterEquipment_Assembly:OnLoadEquipIcon(Image)
  if Image then
    self.WidgetBinding.CharacterEquipment_Exhibit_Image_Icon_SetBrushFromTexture = Image
    local Mat = self.WidgetBP.CharacterEquipment_Exhibit.Image_Icon_1:GetDynamicMaterial()
    if Mat then
      Mat:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function c_UMG_CharacterEquipment_Assembly:OnShowLocked(UID, Locked)
  local Len = #self.EquipDataList
  for i = 1, Len do
    if self.EquipDataList[i].UID == UID then
      local Widget = self.WidgetBP.UniFallView_Equipment:GetEntryWidgetFromItem(i - 1)
      if Widget then
        Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Slot_CornerGroup:SetActiveByTag("CharacterCoreEquipment")
        local EquipItemWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
        local EquipLocked = Locked
        EquipItemWidget.ItemState:WBPSetActive(EquipLocked)
        local ShowLock = EquipLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
        EquipItemWidget.ItemState:SetVisibility(ShowLock)
      end
    end
  end
end

function c_UMG_CharacterEquipment_Assembly:OnExitKeyExecute()
  self.bExitFromKey = true
  self:OnCloseFunction()
  return true
end

function c_UMG_CharacterEquipment_Assembly:OnCloseFunction()
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("MainHeadListVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("MainTabListVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("MainCloseButtonVis", UE.ESlateVisibility.Visible)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("MainCharacterTitleVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Equipment)
end

function c_UMG_CharacterEquipment_Assembly:BindEvent_BtnChange_ButtonClickedEvent()
  local SelectIndex = self.CurSeleEquip
  if not SelectIndex or SelectIndex <= 0 then
    return
  end
  if not self.CurInstID then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Assembly:BindEvent_BtnChange_ButtonClickedEvent CurInstID is nil")
    return
  end
  local SelectEquipData = self.EquipDataList[SelectIndex]
  if not SelectEquipData then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Assembly:BindEvent_BtnChange_ButtonClickedEvent SelectEquipData is nil")
    return
  end
  local EquipLevel = SelectEquipData.Level
  if EquipLevel > self.CurCharacterLevel then
    self:GetTrainingModule():ShowToastWidgetByID(1011900023)
    return
  end
  local SelectEquipUID = SelectEquipData.UID
  local CurEquipUID = self.CurSlotEquipData and self.CurSlotEquipData.UID
  if self.HasEquip and CurEquipUID == SelectEquipUID then
    self.PlayerDetailDataModule:Request_EquipmentUnWear(SelectEquipUID, self.CurInstID)
    return
  end
  local OwnerID = self.CEDataSystem:OnGetEquipOwnerID(SelectEquipUID)
  if OwnerID then
    self:OnShowPopUpTips(OwnerID)
  else
    self:OnEquipmentWear()
  end
end

function c_UMG_CharacterEquipment_Assembly:OnShowPopUpTips(OwnerID)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(1011900039)
  local characterID = self.PlayerDetailDataModule:GetCharacterIDByInstID(OwnerID)
  local characterName = ""
  if characterID == self.PlayerDetailDataModule:GetCurrentMainCharacterID() then
    local player_info = _SP.NetWork:GetPlayerInfo()
    characterName = nil ~= player_info and player_info.role_name or ""
  else
    characterName = self.PlayerDetailDataModule:GetCharacterNameFromTable(characterID)
  end
  args.content = _SP.LocalizeUtil.FormatText(tips, characterName)
  args.confirmCallBack = self.OnEquipmentWear
  args.cancelCallBack = self.OnClickCancel
  args.luaObject = self
  self:GetTrainingModule():OnOpenDialog(args)
end

function c_UMG_CharacterEquipment_Assembly:OnEquipmentWear()
  self.PlayerDetailDataModule:Request_EquipmentWear(self.EquipDataList[self.CurSeleEquip].UID, self.CurInstID)
end

function c_UMG_CharacterEquipment_Assembly:OnClickCancel()
end

function c_UMG_CharacterEquipment_Assembly:BindEvent_BtnEnhance_ButtonClickedEvent()
  if not self.CurSeleEquip or self.CurSeleEquip <= 0 then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Assembly:BindEvent_BtnChange_ButtonClickedEvent CurSeleEquip is nil")
    return
  end
  local curEquipUID = self.EquipDataList[self.CurSeleEquip].UID or 0
  self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.EquipmentRefine, {SelectTabIndex = nil, EquipmentUid = curEquipUID})
end

function c_UMG_CharacterEquipment_Assembly:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
  self:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
end

function c_UMG_CharacterEquipment_Assembly:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  if nil == params then
    return
  end
  if training_func_current ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.EquipmentWear then
    return
  end
  local CurSlot = params.CurSlot
  if self.CEDataSystem then
    self.CEDataSystem:OnSetCurEquipSlot(CurSlot)
  end
end

function c_UMG_CharacterEquipment_Assembly:BindEvent_Btn_Compare_ButtonClickedEvent()
  self.IsShowCompare = not self.IsShowCompare
  self:UpdateCompareVis()
  self:StopAnimation("Compare_In")
  self:StopAnimation("Compare_Out")
  self:PlayAnimation(self.IsShowCompare and "Compare_In" or "Compare_Out")
end

function c_UMG_CharacterEquipment_Assembly:UpdateCompareVis()
  self.WidgetBP.Btn_Compare:WBPSetActive(self.IsShowCompare)
  local IsMainEquip = self.CurSlotEquipData and self.CurSlotEquipData.IsMainEquipment
  self.WidgetBinding.NoEquipOnVis = self.HasEquip and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.CoreEquipCompareVis = self.HasEquip and IsMainEquip and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.BaseEquipCompareVis = not (not self.HasEquip or IsMainEquip) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_CharacterEquipment_Assembly:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnCloseFunction()
end

local json = require("Util/Json/dkjson")

function c_UMG_CharacterEquipment_Assembly:ReportEquipmentSort()
  if self.PlayerDetailDataModule == nil then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local cur_slot = self.CEDataSystem:OnGetCurEquipSlot()
  local main_slot = self.PlayerDetailDataModule:GetMainEquipmentSlot()
  local equipment_position = math.tointeger(cur_slot)
  if nil == equipment_position then
    return
  end
  local sort_content = math.tointeger(self.EquipSortList[self.CurSort].ItemFilterSortType)
  if nil == sort_content then
    return
  end
  local sort_type = math.tointeger(self.CurOrder)
  if nil == sort_type then
    return
  end
  local event_data = training_module:BorrowReportTable()
  event_data.equipment_type = cur_slot == main_slot and 2 or 1
  event_data.equipment_position = equipment_position
  event_data.sort_content = sort_content
  event_data.sort_type = sort_type
  training_module:ReportCharacterTraining("Click", "Equipment_System", "Equipment_Sort", event_data)
end

function c_UMG_CharacterEquipment_Assembly:ReportEquipmentFilter(equipment_filter_context)
  if self.PlayerDetailDataModule == nil then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local event_data = training_module:BorrowReportTable()
  local cur_equip_slot = self.CEDataSystem:OnGetCurEquipSlot()
  event_data.equipment_position = cur_equip_slot
  if cur_equip_slot == self.PlayerDetailDataModule:GetMainEquipmentSlot() then
    local mark = {}
    local character_id = {}
    if equipment_filter_context.enchant_affix_none then
      mark[#mark + 1] = 1
    end
    if equipment_filter_context.enchant_affix_suitable_character_id_list then
      for _, suitable_character_id in ipairs(equipment_filter_context.enchant_affix_suitable_character_id_list) do
        if 0 == suitable_character_id then
          mark[#mark + 1] = 2
        else
          character_id[#character_id + 1] = suitable_character_id
        end
      end
    end
    event_data.filter_content = json.encode({mark = mark, character_id = character_id})
    training_module:ReportCharacterTraining("Click", "Equipment_System", "Equipment_Filter_Core", event_data)
  else
    if not _SP.SystemFunctionController:IsGroupDeActivating("EquipmentFilterUI") then
      return
    end
    local lock_state = 0
    if equipment_filter_context.is_lock == true then
      lock_state = 1
    elseif equipment_filter_context.is_lock == false then
      lock_state = 2
    end
    local wear_state = 0
    if true == equipment_filter_context.has_owner then
      wear_state = 1
    elseif false == equipment_filter_context.has_owner then
      wear_state = 2
    end
    event_data.filter_content = json.encode({
      suit = equipment_filter_context.suit_id_list or {},
      rare = equipment_filter_context.rare_list or {},
      main_attr = equipment_filter_context.main_attribute_list or {},
      sub_attr = equipment_filter_context.sub_attribute_list or {},
      lock_state = lock_state,
      wear_state = wear_state
    })
    training_module:ReportCharacterTraining("Click", "Equipment_System", "Equipment_Filter_Normal", event_data)
  end
end

return c_UMG_CharacterEquipment_Assembly
