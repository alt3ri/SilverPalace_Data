local s_WP_WP_FightTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WP_FightTestSystem:OnConstruct()
  self.CPPEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattlePrefixSystemEvent, self, self.OnBattlePrefixSystemEvent)
end

function s_WP_WP_FightTestSystem:OnInitialize()
end

function s_WP_WP_FightTestSystem:OnActive(WaitingList)
  local BattlePrefixSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterPrefixSystem.StaticClass())
  if nil ~= BattlePrefixSystem and BattlePrefixSystem:LoadBattleFieldAssets() then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("s_WP_WP_FightTestSystem:OnActive")
  end
end

function s_WP_WP_FightTestSystem:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.CPPEventID)
  self.CPPEventID = nil
end

function s_WP_WP_FightTestSystem:OnBattlePrefixSystemEvent(EventType)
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
      self.ParentSubModule:GetOtherSubModule("BattleFieldModule"):OnBattlePreStart(BattleFieldID)
      self.ParentSubModule:GetOtherSubModule("BattleFieldModule"):StartBattleFieldByHandle(AssetLoadHandle)
    end
  end
end

return s_WP_WP_FightTestSystem
