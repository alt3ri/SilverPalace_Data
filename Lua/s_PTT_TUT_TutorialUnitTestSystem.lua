local s_PTT_TUT_TutorialUnitTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_PTT_TUT_TutorialUnitTestSystem:OnActive(WaitingList)
  local BattlePrefixSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterPrefixSystem.StaticClass())
  if nil ~= BattlePrefixSystem then
    local DungeonID = BattlePrefixSystem:GetPlayerTutorialDungeonID()
    local CombatTutorialModule = self.ParentSubModule:GetOtherSubModule("CombatTutorial")
    if nil ~= DungeonID and DungeonID > 0 and nil ~= CombatTutorialModule and CombatTutorialModule:HasCombatTutorialConfig(DungeonID) then
      return
    end
    local PlayerTutorialModule = self.ParentSubModule:GetOtherSubModule("PlayerTutorial")
    if PlayerTutorialModule and DungeonID > 0 then
      self.LoadHandle = PlayerTutorialModule:LoadPlayerTutorialByDungeonID(DungeonID, self, self.OnPlayerTutorialLoaded)
      if nil ~= self.LoadHandle then
        self.WaitingListHandle = WaitingList:RegisterWaitingList("s_PTT_TUT_TutorialUnitTestSystem:OnActive LoadPlayerTutorialByDungeonID:" .. DungeonID)
      end
      local charTutorialUI = self.ParentSubModule:GetOtherSubModule("CharacterTutorialUI")
      if charTutorialUI then
        local charTutorialUISystem = charTutorialUI:GetSubModuleSystem("CharacterTutorialUISystem")
        if charTutorialUISystem then
          charTutorialUISystem:OnEnterAlready(DungeonID)
        end
      end
    end
  end
end

function s_PTT_TUT_TutorialUnitTestSystem:OnPlayerTutorialLoaded(AssetLoadHandle)
  if self.WaitingListHandle ~= nil then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  local PlayerTutorialModule = self.ParentSubModule:GetOtherSubModule("PlayerTutorial")
  if PlayerTutorialModule then
    PlayerTutorialModule:ReleasePlayerTutorialLoadHandle(self.LoadHandle)
    self.LoadHandle = nil
    local playerTutorialMonsters = PlayerTutorialModule:GetPlayerTutorialMonsters()
    local BattlePrefixSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterPrefixSystem.StaticClass())
    if nil ~= BattlePrefixSystem then
      BattlePrefixSystem:StartPlayerTutorialBattleField(playerTutorialMonsters)
      local BattleFieldID = BattlePrefixSystem:GetBattleFieldID()
      local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
      if nil ~= BattleFieldModule then
        BattleFieldModule:OnBattlePreStart(BattleFieldID, false)
        BattleFieldModule:StartBattleFieldByHandle(AssetLoadHandle)
        local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
        local NPCEnterBattle = self.ParentSubModule:GetOtherSubModule("NPCEnterBattle")
        if nil ~= RoleManagerSubModule and nil ~= NPCEnterBattle then
          local CharacterOperatorSystem = RoleManagerSubModule:GetSubModuleSystem("CharacterOperatorSystem")
          if nil ~= CharacterOperatorSystem then
            CharacterOperatorSystem:RefreshBattleAttributesToCharacters()
            CharacterOperatorSystem:InitCharacterAffix()
          end
          NPCEnterBattle:NormalEnterBattle()
        end
        PlayerTutorialModule:StartPlayerTutorial()
      end
    end
  end
end

return s_PTT_TUT_TutorialUnitTestSystem
