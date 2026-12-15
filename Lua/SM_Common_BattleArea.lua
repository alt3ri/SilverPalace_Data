local SM_Common_BattleArea = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattleArea.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleArea/SMC_Common_BattleArea"):New()
SM_Common_BattleArea.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleArea/SL_Common_BattleArea"):New()

function SM_Common_BattleArea:OnInitialize(MainModuleConfig)
  _SP.Logger.Log(string.format("SM_Common_BattleArea:OnInitialize"))
end

function SM_Common_BattleArea:OnUnInitialize(MainModuleConfig)
end

function SM_Common_BattleArea:StartBattleAreaWithParam(BattleAreaID, Param)
  return self.SubSystems.BattleArea:StartBattleAreaWithParam(BattleAreaID, Param)
end

function SM_Common_BattleArea:IsTargetInBattleArea(InBattleAreaID, TargetLocation)
  return self.SubSystems.BattleArea:IsTargetInBattleArea(InBattleAreaID, TargetLocation)
end

function SM_Common_BattleArea:IsBattleAreaActive(InBattleAreaID)
  return self.SubSystems.BattleArea:IsBattleAreaActive(InBattleAreaID)
end

function SM_Common_BattleArea:FindBattleAreaByLocation(TargetLocation, bPrintError)
  return self.SubSystems.BattleArea:FindBattleAreaByLocation(TargetLocation, bPrintError)
end

function SM_Common_BattleArea:CheckBattleAreaIsReady(BattleAreaID)
  return self.SubSystems.BattleArea:CheckBattleAreaIsReady(BattleAreaID)
end

function SM_Common_BattleArea:BattleAreaWallStartByID(BattleAreaID)
  self.SubSystems.BattleArea:BattleAreaWallStartByID(BattleAreaID)
end

function SM_Common_BattleArea:GetBattleFieldID(BattleAreaID)
  return self.SubSystems.BattleArea:GetBattleFieldID(BattleAreaID)
end

function SM_Common_BattleArea:NotifyStartBattleField(InBattleAssetLoadHandle)
  self.SubSystems.BattleArea:NotifyStartBattleField(InBattleAssetLoadHandle)
end

function SM_Common_BattleArea:CreateBattleAreaForDungeon(BattleAreaID, BattleFieldID, Callback)
  self.SubSystems.BattleArea:CreateBattleAreaForDungeon(BattleAreaID, BattleFieldID, Callback)
end

function SM_Common_BattleArea:DestroyBattleAreaForDungeon(BattleAreaID)
  self.SubSystems.BattleArea:DestroyBattleAreaForDungeon(BattleAreaID)
end

function SM_Common_BattleArea:NotifyBattleFinishChangeState()
  self.SubSystems.BattleArea:NotifyBattleFinishChangeState()
end

return SM_Common_BattleArea
