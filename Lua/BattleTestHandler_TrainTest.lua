local BattleTestHandler_TrainTest = _SP.MakeClass("Module/MainModule_CommonBattleTest/BattleTestHandler/BattleTestHandler_Base")
local COMMON_BATTLE_TEST_DEBUG_PANEL_NAME = "TrainTest"

function BattleTestHandler_TrainTest:OnConstruct()
  self.CharacterCreatedEventID = nil
  self.CustomEnterBattle = true
end

function BattleTestHandler_TrainTest:OnInitializeNetworkData(WaitingList)
end

function BattleTestHandler_TrainTest:OnInitialize(WaitingList)
  _SP.Logger.Log("BattleTestHandler_TrainTest:OnInitialize")
  if _SP.CppEventCenter ~= nil then
    self.CharacterCreatedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnRoleManagerCharacterCreated)
  end
  local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("s_CBT_GameFlowSystem:OnNPCDebugSystemReady BattleFieldModule is nil")
    return
  else
    local FirstSlotCharacterID = self:GetFirstSlotDebugCharacterID()
    if nil ~= FirstSlotCharacterID then
      local PlayerTeamPawnIDs = {
        FirstSlotCharacterID,
        0,
        0,
        0
      }
      BattleFieldModule:CachePlayerTeamPawnID(PlayerTeamPawnIDs)
    end
  end
end

function BattleTestHandler_TrainTest:OnActive(WaitingList)
  _SP.Logger.Log("BattleTestHandler_TrainTest:OnActive triggering extra PSM preload")
  self:RequestExtraPSMLoad()
  local NPCEnterBattle = self.ParentSubModule:GetOtherSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattle then
    NPCEnterBattle:ForceEnterBattle()
  end
end

function BattleTestHandler_TrainTest:OnClear(WaitingList)
end

function BattleTestHandler_TrainTest:OnUnInitialize()
  if self.CharacterCreatedEventID ~= nil and nil ~= _SP.CppEventCenter then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterCreatedEventID)
    self.CharacterCreatedEventID = nil
  end
end

function BattleTestHandler_TrainTest:OnRoleManagerCharacterCreated()
  _SP.Logger.Log("BattleTestHandler_TrainTest:OnRoleManagerCharacterCreated")
  self:RequestExtraPSMLoad()
end

function BattleTestHandler_TrainTest:RequestExtraPSMLoad()
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil == RoleManager then
    _SP.Logger.LogWarn("BattleTestHandler_TrainTest:RequestExtraPSMLoad RoleManager is nil")
    return
  end
  RoleManager:RequestExtraPSMLoad("SM_NikkeShoot")
  RoleManager:RequestExtraPSMLoad("SM_ExtraStrafe")
end

function BattleTestHandler_TrainTest:GetFirstSlotDebugCharacterID()
  local CharacterTeamDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTeamDebugTable)
  if nil == CharacterTeamDebugTable then
    _SP.Logger.LogCfgError("C_CharacterTeamDebugTable", nil, nil, "BattleTestHandler_TrainTest:GetFirstSlotDebugCharacterID: CharacterTeamDebugTable is nil.")
    return nil
  end
  local FirstSlotIndex, FirstSlotCharacterID
  for _, DebugCharacterInfo in pairs(CharacterTeamDebugTable) do
    local SlotIndex = tonumber(DebugCharacterInfo.DefaultCreate)
    if nil ~= SlotIndex and SlotIndex > 0 and (nil == FirstSlotIndex or FirstSlotIndex > SlotIndex) then
      FirstSlotIndex = SlotIndex
      FirstSlotCharacterID = tonumber(DebugCharacterInfo.character_id)
    end
  end
  if nil == FirstSlotCharacterID or FirstSlotCharacterID <= 0 then
    _SP.Logger.LogError("BattleTestHandler_TrainTest:GetFirstSlotDebugCharacterID: can't find first slot character in C_CharacterTeamDebugTable.")
    return nil
  end
  _SP.Logger.Log("BattleTestHandler_TrainTest:GetFirstSlotDebugCharacterID: FirstSlotCharacterID=" .. tostring(FirstSlotCharacterID) .. " DefaultCreate=" .. tostring(FirstSlotIndex))
  return FirstSlotCharacterID
end

return BattleTestHandler_TrainTest
