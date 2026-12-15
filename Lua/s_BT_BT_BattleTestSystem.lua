local s_BT_BT_BattleTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BT_BT_BattleTestSystem:OnConstruct()
  self.CPPEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattlePrefixSystemEvent, self, self.OnBattlePrefixSystemEvent)
end

function s_BT_BT_BattleTestSystem:OnInitialize()
end

function s_BT_BT_BattleTestSystem:OnActive(WaitingList)
  local WorldStateSystem = _SP.WorldStateSystem
  if nil ~= WorldStateSystem then
    WorldStateSystem:OnBattleStartDirectly()
  else
    _SP.Logger.LogWarn("s_BT_BT_BattleTestSystem:OnActive WorldStateSystem is nil")
  end
  self:NormalEnterBattle()
  local BattlePrefixSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterPrefixSystem.StaticClass())
  if nil ~= BattlePrefixSystem and BattlePrefixSystem:LoadBattleFieldAssets() then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("s_BT_BT_BattleTestSystem:OnActive")
  end
end

function s_BT_BT_BattleTestSystem:OnUnInitialize()
  if self.CPPEventID ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPEventID)
    self.CPPEventID = nil
  end
end

function s_BT_BT_BattleTestSystem:NormalEnterBattle()
  local ParentSubModule = self.ParentSubModule
  if nil == ParentSubModule then
    _SP.Logger.LogWarn("s_BT_BT_BattleTestSystem:NormalEnterBattle ParentSubModule is nil")
    return
  end
  local NPCEnterBattle = ParentSubModule:GetOtherSubModule("NPCEnterBattle")
  if nil == NPCEnterBattle then
    _SP.Logger.LogWarn("s_BT_BT_BattleTestSystem:NormalEnterBattle NPCEnterBattle is nil")
    return
  end
  local RoleManagerSubModule = ParentSubModule:GetOtherSubModule("RoleManager")
  if nil == RoleManagerSubModule then
    _SP.Logger.LogWarn("s_BT_BT_BattleTestSystem:NormalEnterBattle RoleManager is nil")
    return
  end
  local CharacterOperatorSystem = RoleManagerSubModule:GetSubModuleSystem("CharacterOperatorSystem")
  if nil ~= CharacterOperatorSystem then
    CharacterOperatorSystem:RefreshBattleAttributesToCharacters()
    CharacterOperatorSystem:InitCharacterAffix()
  end
  NPCEnterBattle:NormalEnterBattle()
end

function s_BT_BT_BattleTestSystem:OnBattlePrefixSystemEvent(EventType)
  if self.WaitingListHandle ~= nil then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  local BattlePrefixSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterPrefixSystem.StaticClass())
  if nil ~= BattlePrefixSystem then
    local BattleFieldID = BattlePrefixSystem:GetBattleFieldID()
    if BattleFieldID > 0 then
      local AssetLoadHandle = BattlePrefixSystem:GetBattleFieldAssetLoadHandle()
      BattlePrefixSystem:StartBattleField()
      local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
      if nil ~= BattleFieldModule then
        BattleFieldModule:OnBattlePreStart(BattleFieldID)
        BattleFieldModule:StartBattleFieldByHandle(AssetLoadHandle)
      end
    end
  end
end

return s_BT_BT_BattleTestSystem
