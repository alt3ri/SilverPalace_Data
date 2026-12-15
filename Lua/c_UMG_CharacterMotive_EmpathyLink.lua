local c_UMG_CharacterMotive_EmpathyLink = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterMotive_EmpathyLink:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SkillDetail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsertion_Text_AutoInsertion_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_EmpathyLink_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_EmpathyLink_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_IntroTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsertion_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_EmpathyLink_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TrainingModule = self.ParentSubModule:GetTrainingModule()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.Popup = self:GetOtherSubModule("Popup")
  self.CurMotiveData = {}
  self.CostMotiveList = {}
  self.ItemWidgetDelegateList = {}
  self.bindItemClick = {}
  self.bindItemReduceClick = {}
  self.bindItemReduceClickOnGamepad = {}
  self:SetWidgetLuaBindingLocalizedText("CharShow_AutoInsertion_UMG_InputPrompt_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("Btn_EmpathyLink_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("CharShow_IntroTitle_UMG_InputPrompt_Txt_Key_Text", 1000001025)
end

function c_UMG_CharacterMotive_EmpathyLink:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterMotive_EmpathyLink:OnShow()
  self.WidgetBP.UniFallView_Item:ClearItems()
  self.WidgetBinding.CharShow_AutoInsertion_Text_AutoInsertion_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900022)
  self.WidgetBP.Btn_EmpathyLink:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900039))
  self.WidgetBinding.CharShow_IntroTitle_Text_Introduction_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900004)
  self.bindMotiveLocked = self.PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnRemoveLockedMotive)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharShow_IntroTitle, 1, false)
end

function c_UMG_CharacterMotive_EmpathyLink:OnShowMotiveInfo()
  local curMotiveUID = self.ParentSubModule:OnGetCurMotiveUID()
  if not curMotiveUID or 0 == curMotiveUID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveInfo CurMotiveUID is nil or zero")
    return
  end
  self.MotiveUID = curMotiveUID
  self.CurMotiveData = self.PlayerDetailDataModule:GetMotiveData(curMotiveUID)
  if not self.CurMotiveData or 0 == _SP.SPUtil.CountTableNum(self.CurMotiveData) then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend:OnShowMotiveInfo CurMotiveData is nil or empty curMotiveUID: " .. curMotiveUID)
    return
  end
  local motiveName = self.PlayerDetailDataModule:GetMotiveName(curMotiveUID)
  self.WidgetBinding.Text_Name_Text = _SP.MultiLanguageManager:GetLanguageTransData(motiveName)
  local RefineMax = self.PlayerDetailDataModule:GetMotiveMaxRefineByTableID(self.CurMotiveData.ID)
  if RefineMax == self.CurMotiveData.Refine then
    self.WidgetBP.CharShow_IntroTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CharShow_AutoInsertion:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.UniFallView_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Max:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Text_Limited:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900044))
    self:OnShowMotiveDesc()
    return
  end
  self.WidgetBP.Overlay_Max:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.CharShow_IntroTitle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.CharShow_AutoInsertion:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UniFallView_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.BindMotiveRefineListChanged then
    self.ParentSubModule:UnRegisterMotiveRefineListChangedDelegate(self.BindMotiveRefineListChanged)
    self.BindMotiveRefineListChanged = nil
  end
  self.BindMotiveRefineListChanged = self.ParentSubModule:RegisterMotiveRefineListChangedDelegate(self, self.OnShowMotiveConsumeItemList)
  self:OnShowMotiveDesc()
  self:OnShowMotiveConsumeItemList()
end

function c_UMG_CharacterMotive_EmpathyLink:OnShowMotive()
  local RefineMax = self.PlayerDetailDataModule:GetMotiveMaxRefineByTableID(self.CurMotiveData.ID)
  if RefineMax == self.CurMotiveData.Refine then
    self.WidgetBP.CharShow_IntroTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CharShow_AutoInsertion:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.UniFallView_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_Max:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Text_Limited:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900044))
    self:OnShowMotiveDesc()
    return
  end
  self.WidgetBP.CharShow_IntroTitle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.CharShow_AutoInsertion:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UniFallView_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Overlay_Max:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:OnShowMotiveDesc()
  self:OnShowMotiveConsumeItemList()
end

function c_UMG_CharacterMotive_EmpathyLink:OnShowMotiveDesc(toRefine)
  local motiveMaxRefine = self.PlayerDetailDataModule:GetMotiveMaxRefineByTableID(self.CurMotiveData.ID)
  local motiveRefine = self.CurMotiveData.Refine
  if motiveMaxRefine > motiveRefine then
    self:SetWidgetLuaBindingValue("Btn_EmpathyLink_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Text_Effect_Text", 1010900041)
    self.toRefine = toRefine or motiveRefine + 1
    self:SetWidgetLuaBindingValue("Text_Level_Text", self.toRefine)
    local desc, descParams = self.PlayerDetailDataModule:GetMotiveEffectDescByTableIDAndRefine(self.CurMotiveData.ID, motiveRefine)
    local desc1, descParams1 = self.PlayerDetailDataModule:GetMotiveEffectDescByTableIDAndRefine(self.CurMotiveData.ID, self.toRefine)
    local descParam = {}
    if descParams and descParams1 then
      for k, v in pairs(descParams) do
        descParam[k] = descParams[k] .. "<Constant>-></>" .. descParams1[k]
      end
    end
    self:SetWidgetLuaBindingLocalizedText("Text_SkillDetail_Text", desc, nil, table.unpack(descParam))
  else
    self:SetWidgetLuaBindingValue("Text_Level_Text", motiveRefine)
    local desc, descParams = self.PlayerDetailDataModule:GetMotiveEffectDescByTableIDAndRefine(self.CurMotiveData.ID, motiveRefine)
    self:SetWidgetLuaBindingLocalizedText("Text_SkillDetail_Text", desc, nil, table.unpack(descParams))
    self:SetWidgetLuaBindingLocalizedText("Text_Effect_Text", 1010900044)
    self:SetWidgetLuaBindingValue("Btn_EmpathyLink_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterMotive_EmpathyLink:OnShowMotiveConsumeItemList(ChooseMotiveDataList)
  self.CostMotiveList = ChooseMotiveDataList or {}
  local Length = #self.CostMotiveList
  self.IsAuto = 0 == Length and true or self.IsAuto
  local Refine = 0
  for _, v in pairs(self.CostMotiveList) do
    if v.Refine then
      Refine = Refine + v.Refine
    end
  end
  local toRefine = 0 == Length and self.CurMotiveData.Refine + 1 or self.CurMotiveData.Refine + Refine
  local motiveMaxRefine = self.PlayerDetailDataModule:GetMotiveMaxRefineByTableID(self.CurMotiveData.ID)
  if toRefine > motiveMaxRefine then
    toRefine = math.floor(motiveMaxRefine)
  end
  self:OnShowMotiveDesc(toRefine)
  local lenAttrList = self.WidgetBP.UniFallView_Item:GetEntryListNum()
  if lenAttrList > 0 then
    self.WidgetBP.UniFallView_Item:ResetAllItems()
  else
    if self.bindInitConsumeItem then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitConsumeItem)
      self.bindInitConsumeItem = nil
    end
    self.bindInitConsumeItem = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnConsumeItemEntryInitialized)
    self.WidgetBP.UniFallView_Item:BP_SetListItems(20)
  end
  local AutoText = self.IsAuto and _SP.MultiLanguageManager:GetLanguageTransData(1011900022) or _SP.MultiLanguageManager:GetLanguageTransData(1011900037)
  self.WidgetBinding.CharShow_AutoInsertion_Text_AutoInsertion_Text = AutoText
end

function c_UMG_CharacterMotive_EmpathyLink:OnConsumeItemEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  _SP.UIManager:SetNavigationContextId(Widget, 3, false)
  Index = Index + 1
  if self.ItemWidgetDelegateList[Index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ItemWidgetDelegateList[Index])
    self.ItemWidgetDelegateList[Index] = nil
  end
  if self.bindItemClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemClick[Index])
    self.bindItemClick[Index] = nil
  end
  self.bindItemClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedItem, Index)
  if self.bindItemReduceClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemReduceClick[Index])
    self.bindItemReduceClick[Index] = nil
  end
  if self.bindItemReduceClickOnGamepad[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemReduceClickOnGamepad[Index])
    self.bindItemReduceClickOnGamepad[Index] = nil
  end
  local motiveData = self.CostMotiveList[Index]
  if not motiveData then
    self.ItemWidgetDelegateList[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, -1)
    return
  end
  Widget.Slot_Reduce:SetActiveByTag("Reduce")
  local ReduceItemWidget = Widget.Slot_Reduce:GetActiveChildWidget()
  self.bindItemReduceClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ReduceItemWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnClickedItemReduce, Index)
  self.bindItemReduceClickOnGamepad[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slot_Reduce_Btn_ClickArea.OnClicked, self, self.OnClickedItemReduce, Index)
  local ItemID = motiveData.ItemID
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveData.Level
  self.ItemWidgetDelegateList[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, Text, nil, true)
  Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterMotive_EmpathyLink:OnClickedItem(DeleID, Index)
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
  if Controller then
    Controller:OnSetListVis(true, false)
  end
  self.ParentSubModule:OnShowMotiveRefineList(true)
end

function c_UMG_CharacterMotive_EmpathyLink:OnClickedItemReduce(DeleID, Index)
  table.remove(self.CostMotiveList, Index)
  self.ParentSubModule:SetAutoMotiveRefineItemList(self.CostMotiveList)
  self:OnShowMotiveConsumeItemList(self.CostMotiveList)
end

function c_UMG_CharacterMotive_EmpathyLink:OnRemoveLockedMotive(MotiveUID, LockState)
  for k, v in ipairs(self.CostMotiveList) do
    if v.UniqueID == MotiveUID and LockState then
      table.remove(self.CostMotiveList, k)
      break
    end
  end
  self.ParentSubModule:SetAutoMotiveRefineItemList(self.CostMotiveList)
  self:OnShowMotiveConsumeItemList(self.CostMotiveList)
end

function c_UMG_CharacterMotive_EmpathyLink:OnHidden()
  for _, v in pairs(self.ItemWidgetDelegateList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ItemWidgetDelegateList = {}
  if self.bindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
    self.bindMotiveLocked = nil
  end
  for _, v in pairs(self.bindItemClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindItemClick = {}
  for _, v in pairs(self.bindItemReduceClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindItemReduceClick = {}
  for _, v in pairs(self.bindItemReduceClickOnGamepad) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindItemReduceClickOnGamepad = {}
  if self.bindInitConsumeItem then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitConsumeItem)
    self.bindInitConsumeItem = nil
  end
  if self.BindMotiveRefineListChanged then
    self.ParentSubModule:UnRegisterMotiveRefineListChangedDelegate(self.BindMotiveRefineListChanged)
    self.BindMotiveRefineListChanged = nil
  end
  self.ParentSubModule:SetAutoMotiveRefineItemList({})
  self.CostMotiveList = {}
end

function c_UMG_CharacterMotive_EmpathyLink:BindEvent_CharShow_AutoInsertion_Btn_Click_OnClicked()
  local CostMotiveList = {}
  self.CostMotiveList = {}
  if self.IsAuto then
    CostMotiveList = self.PlayerDetailDataModule:GetMotiveRefineUpCostPlan(self.MotiveUID)
    if CostMotiveList and _SP.SPUtil.CountTableNum(CostMotiveList) > 0 then
      self.IsAuto = false
    else
      self.Popup:ShowToastWidgetByID(1010900057)
    end
  else
    CostMotiveList = {}
    self.IsAuto = true
  end
  for _, motive_data in pairs(CostMotiveList) do
    self.CostMotiveList[#self.CostMotiveList + 1] = motive_data
  end
  self.ParentSubModule:SetAutoMotiveRefineItemList(self.CostMotiveList)
  self:OnShowMotiveConsumeItemList(self.CostMotiveList)
end

function c_UMG_CharacterMotive_EmpathyLink:BindEvent_Btn_EmpathyLink_ButtonClickedEvent()
  if not self.CostMotiveList or 0 == _SP.SPUtil.CountTableNum(self.CostMotiveList) then
    self.Popup:ShowToastWidgetByID(1011900015)
    return
  end
  local motiveIDList = {}
  local curMotiveRefine = self.PlayerDetailDataModule:GetMotiveRefine(self.MotiveUID)
  local hasLevelUp = false
  local hasEmpathyLink = false
  for _, v in ipairs(self.CostMotiveList) do
    motiveIDList[#motiveIDList + 1] = v.UniqueID
    if v.Refine > 1 then
      hasEmpathyLink = true
    end
    if v.Level > 1 then
      hasLevelUp = true
    end
    curMotiveRefine = curMotiveRefine + v.Refine
  end
  if curMotiveRefine > self.PlayerDetailDataModule:GetMotiveMaxRefine(self.MotiveUID) then
    if self:GetOtherSubModule("Popup") then
      local popup = self.Popup:GetSubModuleSystem("PopupSystem")
      local args = {}
      args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
      args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010900060)
      args.confirmCallBack = self.OnMotiveRefineUp
      args.cancelCallBack = self.OnClickCancel
      args.luaObject = self
      args.dates = {
        motiveIDList = motiveIDList,
        motiveID = self.MotiveUID
      }
      if popup then
        popup:OnOpenDialog(args)
      end
    end
  elseif hasEmpathyLink or hasLevelUp then
    local Content = ""
    if hasEmpathyLink and hasLevelUp then
      Content = _SP.MultiLanguageManager:GetLanguageTransData(1010900184)
    elseif hasEmpathyLink then
      Content = _SP.MultiLanguageManager:GetLanguageTransData(1010900183)
    elseif hasLevelUp then
      Content = _SP.MultiLanguageManager:GetLanguageTransData(1010900182)
    end
    if self:GetOtherSubModule("Popup") then
      local popup = self.Popup:GetSubModuleSystem("PopupSystem")
      local args = {}
      args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
      args.content = Content
      args.confirmCallBack = self.OnMotiveRefineUp
      args.cancelCallBack = self.OnClickCancel
      args.luaObject = self
      args.dates = {
        motiveIDList = motiveIDList,
        motiveID = self.MotiveUID
      }
      if popup then
        popup:OnOpenDialog(args)
      end
    end
  else
    self.ParentSubModule:EnterRefineUpFlow(self.MotiveUID, motiveIDList)
  end
end

function c_UMG_CharacterMotive_EmpathyLink:OnClickCancel()
end

function c_UMG_CharacterMotive_EmpathyLink:OnMotiveRefineUp(dates)
  self.ParentSubModule:EnterRefineUpFlow(dates.motiveID, dates.motiveIDList)
end

function c_UMG_CharacterMotive_EmpathyLink:PlayMotiveRefineUpAnimation()
  self:OnShowMotive()
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
  if Controller then
    Controller:PlayCardAnimation(3)
  end
end

function c_UMG_CharacterMotive_EmpathyLink:OnItemLongPressByGamepad()
  local ItemListIds = {}
  if self.CostMotiveList then
    for _, v in ipairs(self.CostMotiveList) do
      table.insert(ItemListIds, v.ItemID)
    end
  end
  if #ItemListIds <= 0 then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:OnShowPropsTips({ItemListIds = ItemListIds, CurClickIndex = 1}, "c_UMG_CharacterMotive_EmpathyLink")
end

return c_UMG_CharacterMotive_EmpathyLink
