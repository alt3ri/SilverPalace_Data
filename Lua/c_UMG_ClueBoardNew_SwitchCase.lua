local lt_CSM_CBN_CaseEndingUI = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseEndingUI")
local c_UMG_ClueBoardNew_SwitchCase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoardNew_SwitchCase:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.EntryInitializedBindID = nil
  self.EntryReleasedBindID = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CaseList = {}
  self.EntryBindMap = {}
  self.CurrentSelectedCaseID = 0
  self._PrevSelectedCaseID = 0
  self.CurrentCaseType = 0
  self.CaseTypeEnum = _SP.DataManager.DataEnumTypeConfig.CaseType
  local mainSys = self.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  self.TypeRenderMap = {
    [self.CaseTypeEnum.Main] = {
      SwitchIndex = mainSys:GetSwitcherContentIndexForCaseType(self.CaseTypeEnum.Main),
      BgImageName = "Img_Bg_Main"
    },
    [self.CaseTypeEnum.Side] = {
      SwitchIndex = mainSys:GetSwitcherContentIndexForCaseType(self.CaseTypeEnum.Side),
      BgImageName = "Img_Bg_Side"
    },
    [self.CaseTypeEnum.Deduction] = {
      SwitchIndex = mainSys:GetSwitcherContentIndexForCaseType(self.CaseTypeEnum.Deduction),
      BgImageName = "Img_Bg_Deduction"
    },
    [self.CaseTypeEnum.Region] = {
      SwitchIndex = mainSys:GetSwitcherContentIndexForCaseType(self.CaseTypeEnum.Region),
      BgImageName = "Img_Bg_Region"
    }
  }
end

function c_UMG_ClueBoardNew_SwitchCase:OnUnInitialize()
  self:_ClearEntryBinds()
  if self.EntryInitializedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID)
    self.EntryInitializedBindID = nil
  end
  if self.EntryReleasedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryReleasedBindID)
    self.EntryReleasedBindID = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_ClueBoardNew_SwitchCase:OnShow()
  self:_BindEntryInitialized()
  self:_ApplySidePanelStaticLocalizedTexts()
  self:RefreshCaseList()
end

function c_UMG_ClueBoardNew_SwitchCase:_ApplySidePanelStaticLocalizedTexts()
  local mlIdTitle = 1755100026
  local mlIdDes = 1755100034
  self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_Text", mlIdTitle)
  self:SetWidgetLuaBindingLocalizedText("UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_Text", mlIdDes)
end

function c_UMG_ClueBoardNew_SwitchCase:OnHidden()
end

function c_UMG_ClueBoardNew_SwitchCase:RefreshCaseList()
  local mainSys = self.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  local allCases = mainSys.CaseSys:GetCaseList() or {}
  self.CurrentSelectedCaseID = self.ParentSubModule:GetCurrentCaseID() or 0
  self.CurrentCaseType = mainSys.CaseSys:GetCaseType(self.CurrentSelectedCaseID) or 0
  local filtered = {}
  for _, caseObj in ipairs(allCases) do
    if mainSys.CaseSys:GetCaseType(caseObj.CaseID) == self.CurrentCaseType then
      filtered[#filtered + 1] = caseObj
    end
  end
  table.sort(filtered, function(a, b)
    return a.CaseID < b.CaseID
  end)
  self.CaseList = filtered
  self:_ClearEntryBinds()
  self.WidgetBP.UniFallView_Item:BP_SetListItems(#filtered)
end

function c_UMG_ClueBoardNew_SwitchCase:_OnEntryInitialized(DelegateID, EntryID, EntryWidget)
  local idx = EntryID + 1
  local caseObj = self.CaseList and self.CaseList[idx] or nil
  if not caseObj then
    return
  end
  local caseID = caseObj.CaseID or 0
  local caseCfg = caseObj.CaseUICfg or nil
  self:_RenderEntry(EntryID, EntryWidget, caseObj, caseCfg, caseID)
end

function c_UMG_ClueBoardNew_SwitchCase:_OnEntryClicked(DelegateID, CaseID, EntryWidget)
  if CaseID == self.CurrentSelectedCaseID then
    return
  end
  self._PrevSelectedCaseID = self.CurrentSelectedCaseID
  self.CurrentSelectedCaseID = CaseID
  self.ParentSubModule:SetCurrentCaseID(CaseID)
  self.ParentSubModule.Delegate_SwitchBoard:Broadcast(CaseID)
  self.ParentSubModule:GetSubModuleSystem("CaseBoardMain"):BroadcastSwitchCase(CaseID)
  self:_ApplySelectionOnAllVisibleEntries()
end

function c_UMG_ClueBoardNew_SwitchCase:_ApplySelectionOnAllVisibleEntries()
  local uf = self.WidgetBP and self.WidgetBP.UniFallView_Item
  local list = self.CaseList or {}
  if not (uf and uf.GetEntryWidgetFromItem) or 0 == #list then
    return
  end
  for entryId = 0, #list - 1 do
    local w = uf:GetEntryWidgetFromItem(entryId)
    local caseObj = list[entryId + 1]
    local cid = caseObj and caseObj.CaseID or 0
    if w then
      self:_SetEntrySelectionVisual(w, cid)
    end
  end
end

function c_UMG_ClueBoardNew_SwitchCase:_SetEntrySelectionVisual(EntryWidget, caseID)
  local anim = EntryWidget and EntryWidget.Select
  if not anim then
    return
  end
  local wasPreviouslySelected = caseID == self._PrevSelectedCaseID
  local isNowSelected = caseID == self.CurrentSelectedCaseID
  if wasPreviouslySelected and not isNowSelected then
    EntryWidget:PlayAnimationReverse(anim)
  elseif isNowSelected then
    EntryWidget:PlayAnimation(anim)
  end
  if EntryWidget.UMG_Common_Hover then
    EntryWidget.UMG_Common_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_SwitchCase:_OnEntryReleased(DelegateID, EntryID, EntryWidget)
  if not EntryWidget then
    return
  end
  local selectImg = EntryWidget.Img_Select
  if selectImg and selectImg.SetRenderOpacity then
    selectImg:SetRenderOpacity(0.0)
  end
end

function c_UMG_ClueBoardNew_SwitchCase:_BindEntryInitialized()
  if self.EntryInitializedBindID then
    return
  end
  self.EntryInitializedBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self._OnEntryInitialized)
  self.EntryReleasedBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self._OnEntryReleased)
end

function c_UMG_ClueBoardNew_SwitchCase:_RenderEntry(EntryID, EntryWidget, caseObj, caseCfg, caseID)
  if not caseCfg then
    return
  end
  self:_ApplyCommon(EntryWidget, caseCfg, caseID)
  self:_ApplyTypeVisual(EntryWidget, caseObj, caseCfg, caseID)
  self:_BindEntryClick(EntryID, EntryWidget, caseID)
end

function c_UMG_ClueBoardNew_SwitchCase:_ApplyCommon(EntryWidget, caseCfg, caseID)
  if caseCfg and caseCfg.NameID then
    EntryWidget.Txt_CaseName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(caseCfg.NameID))
  end
  self:_SetEntrySelectionVisual(EntryWidget, caseID)
end

function c_UMG_ClueBoardNew_SwitchCase:_OnEntryHovered(DelegateID, caseID, EntryWidget)
  if not EntryWidget then
    return
  end
  if caseID == self.CurrentSelectedCaseID then
    return
  end
  local h = EntryWidget.UMG_Common_Hover
  if h and h.SetVisibility then
    h:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ClueBoardNew_SwitchCase:_OnEntryUnhovered(DelegateID, EntryWidget)
  if not EntryWidget then
    return
  end
  local h = EntryWidget.UMG_Common_Hover
  if h and h.SetVisibility then
    h:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_SwitchCase:_ApplyTypeVisual(EntryWidget, caseObj, caseCfg, caseID)
  local caseSys = self.ParentSubModule:GetSubModuleSystem("CaseBoardMain").CaseSys
  local caseType = caseSys:GetCaseType(caseID)
  local cfg = self.TypeRenderMap[caseType] or self.TypeRenderMap[self.CaseTypeEnum.Main]
  EntryWidget.Switcher_Bg:SetActiveWidgetIndex(cfg.SwitchIndex)
  self.IconLoader:LoadIcon(caseCfg.CaseListIcon, self, self._OnLoadCaseIcon, EntryWidget, cfg.BgImageName, "Case")
  local finished = lt_CSM_CBN_CaseEndingUI.IsCompleteTagVisible(caseObj, caseID, caseSys and caseSys:IsCaseMultiEnding(caseID))
  self:_ApplyCompleteVisual(EntryWidget, finished, caseCfg, caseType, caseID)
end

function c_UMG_ClueBoardNew_SwitchCase:_ApplyCompleteVisual(EntryWidget, finished, caseCfg, caseType, caseID)
  if caseType == self.CaseTypeEnum.Main then
    if finished and caseCfg and caseCfg.CaseListIconComplete then
      self.IconLoader:LoadIcon(caseCfg.CaseListIconComplete, self, self._OnLoadCaseIcon, EntryWidget, "Img_Bg_Main", "Case")
    end
    if EntryWidget.Side_CompleteTag then
      EntryWidget.Side_CompleteTag:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if EntryWidget.Deduction_CompleteTag then
      EntryWidget.Deduction_CompleteTag:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    return
  end
  local caseSys = self.ParentSubModule:GetSubModuleSystem("CaseBoardMain").CaseSys
  local multiEnding = caseSys and caseSys:IsCaseMultiEnding(caseID) or false
  local completeTag = multiEnding and EntryWidget.Deduction_CompleteTag or EntryWidget.Side_CompleteTag
  local otherTag = multiEnding and EntryWidget.Side_CompleteTag or EntryWidget.Deduction_CompleteTag
  if completeTag then
    completeTag:SetVisibility(finished and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if otherTag then
    otherTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_SwitchCase:_BindEntryClick(EntryID, EntryWidget, caseID)
  local btn = EntryWidget.Btn_ClickArea
  self.EntryBindMap[EntryID] = self.EntryBindMap[EntryID] or {}
  local list = self.EntryBindMap[EntryID]
  table.insert(list, _SP.DelegateEntry:RegisterMulticastCPPDelegate(btn.OnClicked, self, self._OnEntryClicked, caseID, EntryWidget))
  table.insert(list, _SP.DelegateEntry:RegisterMulticastCPPDelegate(btn.OnHovered, self, self._OnEntryHovered, caseID, EntryWidget))
  table.insert(list, _SP.DelegateEntry:RegisterMulticastCPPDelegate(btn.OnUnHovered, self, self._OnEntryUnhovered, EntryWidget))
end

function c_UMG_ClueBoardNew_SwitchCase:_ClearEntryBinds()
  for _, bindList in pairs(self.EntryBindMap or {}) do
    for _, bindID in ipairs(bindList) do
      _SP.DelegateEntry:UnRegisterCppDelegate(bindID)
    end
  end
  self.EntryBindMap = {}
end

function c_UMG_ClueBoardNew_SwitchCase:_OnLoadCaseIcon(IconObject, EntryWidget, ImgName)
  if EntryWidget and EntryWidget[ImgName] and EntryWidget[ImgName].SetBrushFromTexture then
    EntryWidget[ImgName]:SetBrushFromTexture(IconObject)
  end
end

function c_UMG_ClueBoardNew_SwitchCase:BindEvent_Btn_CloseArea_OnClicked()
  local panelCtrl = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  if panelCtrl and panelCtrl.OnTurnToUIopState then
    panelCtrl:OnTurnToUIopState()
  end
end

function c_UMG_ClueBoardNew_SwitchCase:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:BindEvent_Btn_CloseArea_OnClicked()
end

return c_UMG_ClueBoardNew_SwitchCase
