local s_PTT_CUT_CombatUnitTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local COMBAT_TUTORIAL_SUBMODULE_NAME = "CombatTutorial"
local BATTLE_FIELD_SUBMODULE_NAME = "BattleFieldModule"
local ROLE_MANAGER_SUBMODULE_NAME = "RoleManager"
local NPC_ENTER_BATTLE_SUBMODULE_NAME = "NPCEnterBattle"
local CHARACTER_OPERATOR_SYSTEM_NAME = "CharacterOperatorSystem"

local function GetBattlePrefixSystem()
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterPrefixSystem.StaticClass())
end

function s_PTT_CUT_CombatUnitTestSystem:OnActive(WaitingList)
  local BattlePrefixSystem = GetBattlePrefixSystem()
  if nil == BattlePrefixSystem then
    return
  end
  local DungeonID = BattlePrefixSystem:GetPlayerTutorialDungeonID()
  if nil == DungeonID or DungeonID <= 0 then
    return
  end
  local CombatTutorialModule = self.ParentSubModule:GetOtherSubModule(COMBAT_TUTORIAL_SUBMODULE_NAME)
  if nil == CombatTutorialModule then
    _SP.Logger.LogError("s_PTT_CUT_CombatUnitTestSystem:OnActive No SubModule [CombatTutorial]\239\188\140Check SubModuleList")
    return
  end
  if not CombatTutorialModule:HasCombatTutorialConfig(DungeonID) then
    return
  end
  self.DungeonID = DungeonID
  self.LoadHandle = CombatTutorialModule:LoadCombatTutorialByDungeonID(DungeonID, self, self.OnCombatTutorialLoaded)
  if nil == self.LoadHandle then
    _SP.Logger.LogError(string.format("s_PTT_CUT_CombatUnitTestSystem:OnActive DungeonID:%d CombatTutorial load failed, check C_CombatTutorial / C_CombatSteps", DungeonID))
    return
  end
  self.WaitingListHandle = WaitingList:RegisterWaitingList("s_PTT_CUT_CombatUnitTestSystem:OnActive LoadCombatTutorialByDungeonID:" .. DungeonID)
end

function s_PTT_CUT_CombatUnitTestSystem:OnCombatTutorialLoaded(AssetLoadHandle)
  if self.WaitingListHandle ~= nil then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  local CombatTutorialModule = self.ParentSubModule:GetOtherSubModule(COMBAT_TUTORIAL_SUBMODULE_NAME)
  if nil == CombatTutorialModule then
    return
  end
  CombatTutorialModule:ReleaseCombatTutorialLoadHandle(self.LoadHandle)
  self.LoadHandle = nil
  local BattlePrefixSystem = GetBattlePrefixSystem()
  if nil == BattlePrefixSystem then
    return
  end
  BattlePrefixSystem:StartPlayerTutorialBattleField(CombatTutorialModule:GetCombatTutorialMonsters())
  local BattleFieldID = BattlePrefixSystem:GetBattleFieldID()
  local BattleFieldModule = self.ParentSubModule:GetOtherSubModule(BATTLE_FIELD_SUBMODULE_NAME)
  if nil == BattleFieldModule then
    _SP.Logger.LogError("s_PTT_CUT_CombatUnitTestSystem:OnCombatTutorialLoaded BattleFieldModule is nil, cannot start the battle")
    return
  end
  _SP.Logger.LogFormat("s_PTT_CUT_CombatUnitTestSystem:OnCombatTutorialLoaded DungeonID:%s BattleFieldID:%d AssetLoadHandle:%s", tostring(self.DungeonID), BattleFieldID, tostring(AssetLoadHandle))
  BattleFieldModule:OnBattlePreStart(BattleFieldID, false)
  BattleFieldModule:StartBattleFieldByHandle(AssetLoadHandle)
  local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule(ROLE_MANAGER_SUBMODULE_NAME)
  local NPCEnterBattle = self.ParentSubModule:GetOtherSubModule(NPC_ENTER_BATTLE_SUBMODULE_NAME)
  if nil ~= RoleManagerSubModule and nil ~= NPCEnterBattle then
    local CharacterOperatorSystem = RoleManagerSubModule:GetSubModuleSystem(CHARACTER_OPERATOR_SYSTEM_NAME)
    if nil ~= CharacterOperatorSystem then
      CharacterOperatorSystem:RefreshBattleAttributesToCharacters()
      CharacterOperatorSystem:InitCharacterAffix()
    end
    NPCEnterBattle:NormalEnterBattle()
  end
  CombatTutorialModule:StartCombatTutorial()
end

function s_PTT_CUT_CombatUnitTestSystem:OnClear(WaitingList)
  if self.LoadHandle ~= nil then
    if nil ~= self.ParentSubModule then
      local CombatTutorialModule = self.ParentSubModule:GetOtherSubModule(COMBAT_TUTORIAL_SUBMODULE_NAME)
      if nil ~= CombatTutorialModule then
        CombatTutorialModule:ReleaseCombatTutorialLoadHandle(self.LoadHandle)
      end
    end
    self.LoadHandle = nil
  end
  if nil ~= self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self.DungeonID = nil
end

return s_PTT_CUT_CombatUnitTestSystem
