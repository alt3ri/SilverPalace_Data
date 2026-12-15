local s_CSM_CBN_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")

function s_CSM_CBN_Main:OnConstruct()
  self.CaseModule = nil
  self.CaseSys = nil
  self.Delegate_SwitchCase = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CategoryCaseMap = {}
  self.CategoryList = {}
  self.CurrentCategoryID = nil
  self.CurrentCaseID = nil
  self.CurrentCaseIndex = -1
end

function s_CSM_CBN_Main:OnInitialize()
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.CaseSys = self.CaseModule and self.CaseModule.SubSystems.Case or nil
end

function s_CSM_CBN_Main:OnUnInitialize()
  self.CategoryCaseMap = {}
  self.CategoryList = {}
  self.CurrentCategoryID = nil
  self.CurrentCaseID = nil
  self.CurrentCaseIndex = -1
end

function s_CSM_CBN_Main:OnCoreTick(DeltaTime)
  self.ParentSubModule.CaseUIUpdate:Broadcast(DeltaTime)
end

function s_CSM_CBN_Main:BroadcastSwitchCase(CaseID)
  self.Delegate_SwitchCase:Broadcast(CaseID)
end

function s_CSM_CBN_Main:_SwitchMutexGroup(GroupKey, Params)
  _SP.SystemFunctionController:SwitchMutexGroup(GroupKey, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, GroupKey, Params or {}, false)
end

function s_CSM_CBN_Main:RebuildCategoryData()
  self.CategoryCaseMap = {}
  self.CategoryList = {}
  local CaseList = self.CaseSys:GetCaseList() or {}
  for _, CaseObj in pairs(CaseList) do
    local CaseType = self.CaseSys:GetCaseType(CaseObj.CaseID)
    if not self.CategoryCaseMap[CaseType] then
      self.CategoryCaseMap[CaseType] = {}
    end
    table.insert(self.CategoryCaseMap[CaseType], CaseObj)
  end
  for CaseType, CaseSubList in pairs(self.CategoryCaseMap) do
    if #CaseSubList > 0 then
      table.sort(CaseSubList, function(a, b)
        return a.CaseID < b.CaseID
      end)
      table.insert(self.CategoryList, CaseType)
    end
  end
  local TabOrderMap = {}
  local TabRowList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseTabUI) or {}
  for _, Row in pairs(TabRowList) do
    if Row.Type ~= nil and nil ~= Row.Order then
      TabOrderMap[Row.Type] = Row.Order
    end
  end
  table.sort(self.CategoryList, function(a, b)
    local OrderA, OrderB = TabOrderMap[a], TabOrderMap[b]
    if OrderA and OrderB then
      return OrderA < OrderB
    end
    if OrderA then
      return true
    end
    if OrderB then
      return false
    end
    return a < b
  end)
end

function s_CSM_CBN_Main:GetCategoryList()
  return self.CategoryList
end

function s_CSM_CBN_Main:GetCaseListByCategory(CategoryID)
  return self.CategoryCaseMap[CategoryID] or {}
end

function s_CSM_CBN_Main:GetDefaultCategoryID(CategoryList)
  if not CategoryList or 0 == #CategoryList then
    return nil
  end
  return CategoryList[1]
end

function s_CSM_CBN_Main:GetDefaultCaseIndex(CaseList, CategoryID)
  if not CaseList or 0 == #CaseList then
    return 0
  end
  return #CaseList - 1
end

function s_CSM_CBN_Main:SetCurrentCategoryID(CategoryID)
  self.CurrentCategoryID = CategoryID
end

function s_CSM_CBN_Main:GetCurrentCategoryID()
  return self.CurrentCategoryID
end

function s_CSM_CBN_Main:SetCurrentCaseID(CaseID)
  self.CurrentCaseID = CaseID
end

function s_CSM_CBN_Main:GetCurrentCaseID()
  return self.CurrentCaseID
end

function s_CSM_CBN_Main:SetCurrentCaseIndex(CaseIndex)
  self.CurrentCaseIndex = CaseIndex
end

function s_CSM_CBN_Main:GetCurrentCaseIndex()
  return self.CurrentCaseIndex
end

function s_CSM_CBN_Main:EnterClueBoard(CaseID)
  if not CaseID then
    return
  end
  self.ParentSubModule:EnterClueBoard(CaseID)
end

function s_CSM_CBN_Main:GetSwitcherContentIndexForCaseType(caseType)
  local e = _SP.DataManager.DataEnumTypeConfig.CaseType
  if caseType == e.Side then
    return 1
  end
  if caseType == e.Deduction then
    return 2
  end
  if caseType == e.Region then
    return 3
  end
  return 0
end

function s_CSM_CBN_Main:GetDetailPanelCaseListIconImageNameForCaseType(caseType)
  local e = _SP.DataManager.DataEnumTypeConfig.CaseType
  if caseType == e.Side then
    return "Img_Bg_Side"
  end
  if caseType == e.Deduction then
    return "Panel_Bg_Deduction"
  end
  if caseType == e.Region then
    return "Img_DetailIcon"
  end
  return "Img_Bg_Main"
end

function s_CSM_CBN_Main:GetDetailPanelStoryBgForCaseID(caseID)
  local caseType = self.CaseSys:GetCaseType(caseID)
  local idx = self:GetSwitcherContentIndexForCaseType(caseType)
  local imageName = self:GetDetailPanelCaseListIconImageNameForCaseType(caseType)
  return idx, imageName
end

function s_CSM_CBN_Main:GetCaseListIconImageNameForCaseType(caseType)
  local e = _SP.DataManager.DataEnumTypeConfig.CaseType
  if caseType == e.Side then
    return "Img_Side"
  end
  if caseType == e.Deduction then
    return "Img_Deduction"
  end
  if caseType == e.Region then
    return "Img_Region"
  end
  return nil
end

function s_CSM_CBN_Main:ApplySwitcherContentFromCaseID(commonBoard, caseID, iconLoader, owner)
  if not (commonBoard and commonBoard.Switcher_Content and caseID) or not self.CaseSys then
    return
  end
  local caseType = self.CaseSys:GetCaseType(caseID)
  local idx = self:GetSwitcherContentIndexForCaseType(caseType)
  commonBoard.Switcher_Content:SetActiveWidgetIndex(idx)
  local imageName = self:GetCaseListIconImageNameForCaseType(caseType)
  if not (imageName and iconLoader) or not owner then
    return
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, caseID)
  local iconPath = row and row.CaseListIcon or ""
  if "" == iconPath then
    return
  end
  iconLoader:LoadIcon(iconPath, owner, lt_CSM_CBN_CaseWidgetStyleApply._OnMappingImageLoaded, commonBoard, imageName, "CaseListIcon")
end

function s_CSM_CBN_Main:GetCaseTypeTabTitleText(caseType)
  local ml = _SP.MultiLanguageManager
  local T_CASE_TYPE = {
    1755100001,
    1755100002,
    1755100003,
    1755100004
  }
  local e = _SP.DataManager.DataEnumTypeConfig.CaseType
  local idx = 1
  if caseType == e.Side then
    idx = 2
  elseif caseType == e.Deduction then
    idx = 3
  elseif caseType == e.Region then
    idx = 4
  elseif caseType == e.Main or nil == caseType then
    idx = 1
  else
    idx = 1
  end
  return ml:GetLanguageTransData(T_CASE_TYPE[idx])
end

function s_CSM_CBN_Main:GetCaseTypeSubtitleText(caseID)
  if not caseID or not self.CaseSys then
    return self:GetCaseTypeTabTitleText(nil)
  end
  return self:GetCaseTypeTabTitleText(self.CaseSys:GetCaseType(caseID))
end

function s_CSM_CBN_Main:ApplyCommonBoardCaseNameTitle(commonBoard, viewModel, caseID)
  if not (commonBoard and viewModel) or not caseID then
    return
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, caseID)
  if not row or not row.NameID then
    return
  end
  local titleText = _SP.MultiLanguageManager:TryGetLocalizedText(row.NameID)
  if commonBoard.SPTxt_BoardTitleSelect then
    commonBoard.SPTxt_BoardTitleSelect:SetText(titleText)
  end
end

function s_CSM_CBN_Main:ApplyCaseBoardRegionProgressText(commonBoard, caseID)
  if not (commonBoard and caseID) or not self.CaseSys then
    return
  end
  local panelWidget = commonBoard.Panel_RegionProg
  local e = _SP.DataManager.DataEnumTypeConfig.CaseType
  if self.CaseSys:GetCaseType(caseID) ~= e.Region then
    panelWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local caseObj = self.CaseModule and self.CaseModule:GetCaseData(caseID)
  if not caseObj then
    panelWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local progressText = caseObj:GetOnBoardCaseProgressText()
  local prefix = _SP.MultiLanguageManager:GetLanguageTransData(1755100041)
  commonBoard.Text_RegionProg:SetText(string.format("%s %s", prefix, progressText))
  panelWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function s_CSM_CBN_Main:EnterCaseBoard(CaseID)
  if CaseID then
    self:SetCurrentCaseID(CaseID)
    self.ParentSubModule:SetCurrentCaseID(CaseID)
  end
  self:_SwitchMutexGroup("CaseBoard", CaseID and {CaseID = CaseID} or nil)
end

return s_CSM_CBN_Main
