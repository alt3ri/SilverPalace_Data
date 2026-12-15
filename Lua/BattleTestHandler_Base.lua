local BattleTestHandler_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function BattleTestHandler_Base:SetBattleTestContext(GameFlowSystem, BattleTestConfig)
  self.GameFlowSystem = GameFlowSystem
  self.BattleTestConfig = BattleTestConfig
end

function BattleTestHandler_Base:OnConstruct()
end

function BattleTestHandler_Base:OnInitializeNetworkData(WaitingList)
end

function BattleTestHandler_Base:OnInitialize(WaitingList)
end

function BattleTestHandler_Base:OnCoreTick(DeltaTime)
end

function BattleTestHandler_Base:OnActive(WaitingList)
end

function BattleTestHandler_Base:OnClear(WaitingList)
end

function BattleTestHandler_Base:OnUnInitialize()
  self.GameFlowSystem = nil
  self.BattleTestConfig = nil
end

return BattleTestHandler_Base
