local s_CSM_PPUI_ProjectionPuzzle_Fight = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PPUI_ProjectionPuzzle_Fight:OnConstruct(waitingList)
  self.Data_Module = self:GetOtherSubModule("ProjectionPuzzle")
  self.InProjectPuzzle = false
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:OnInitialize(waitingList)
  self.Data_Module = self:GetOtherSubModule("ProjectionPuzzle")
  self.ProjectionPuzzleFightList = self.ViewModel:GetWidgetLuaObject("UMG_ProjectionPuzzle_Fight_List")
  self.ProjectionPuzzleFightNum = self.ViewModel:GetWidgetLuaObject("UMG_ProjectionPuzzle_Fight_Num")
  self:InitData()
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:InitData()
  self.ProjectionItemNum = 3
  self.CurrSelectItemIndex = 1
  self.CurrPercent = 30
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:OnPercentChange(Percent)
  self.CurrPercent = Percent
  self.ProjectionPuzzleFightNum:OnPercentChange(Percent)
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:GetProjectionItemNum()
  return self.ProjectionItemNum
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:GetProjectionSelectItemIndex()
  return self.CurrSelectItemIndex
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:SelectProjectionItem(Index)
  if not Index or Index < 0 then
    return
  end
  self.CurrSelectItemIndex = Index
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:OnInitializeNetworkData(waitingList)
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:OnActive()
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:OnClear(waitingList)
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:OnUnInitialize()
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:EnterProjectionPuzzle(LevelID)
  self.InProjectPuzzle = self.Data_Module:EnterProjectionPuzzle(LevelID)
  return self.InProjectPuzzle
end

function s_CSM_PPUI_ProjectionPuzzle_Fight:GetIsInProjectionPuzzle()
  return self.InProjectPuzzle
end

return s_CSM_PPUI_ProjectionPuzzle_Fight
