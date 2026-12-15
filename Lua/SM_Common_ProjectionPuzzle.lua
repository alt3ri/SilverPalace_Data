local SM_Common_ProjectionPuzzle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_ProjectionPuzzle.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ProjectionPuzzle/SMC_Common_ProjectionPuzzle"):New()
SM_Common_ProjectionPuzzle.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ProjectionPuzzle/SL_Common_ProjectionPuzzle"):New()

function SM_Common_ProjectionPuzzle:OnInitialize()
end

function SM_Common_ProjectionPuzzle:OnUnInitialize()
end

function SM_Common_ProjectionPuzzle:EnterProjectionPuzzle(LevelID)
  return self:GetProjectionPuzzleSystem():EnterProjectionPuzzle(LevelID)
end

function SM_Common_ProjectionPuzzle:GetProjectionPuzzleSettlementData()
  return self:GetProjectionPuzzleSystem():GetProjectionPuzzleSettlementData()
end

function SM_Common_ProjectionPuzzle:GetProjectionPuzzleSystem()
  return self:GetSubModuleSystem("ProjectionPuzzle")
end

return SM_Common_ProjectionPuzzle
