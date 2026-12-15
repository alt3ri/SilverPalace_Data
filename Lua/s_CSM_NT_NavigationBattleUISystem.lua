local s_CSM_NT_NavigationBattleUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_NT_NavigationBattleUISystem:OnInitialize()
  self.MuninCreatedUIDList = {}
  self.UIDList = {}
  self.SocketList = {}
  self.CurrentUID = 0
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
end

function s_CSM_NT_NavigationBattleUISystem:OnUnInitialize()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
  self.MuninCreatedUIDList = {}
  self.UIDList = {}
  self.SocketList = {}
  self.CurrentUID = 0
end

function s_CSM_NT_NavigationBattleUISystem:OnActive(WaitingList)
  self.bActive = true
end

function s_CSM_NT_NavigationBattleUISystem:OnMuninSpecialFireNav()
  local CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local MuninNotNil = false
  if nil ~= CharacterInfoFacade then
    MuninNotNil, self.UIDList, self.SocketList = CharacterInfoFacade:GetMuninPreviewTargetList()
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  for i = 1, self.UIDList:Length() do
    local NavParam = NavModule:GetNavParam()
    NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
    NavParam.ConsumerID = self.UIDList:Get(i)
    NavParam.FunctionConsumerType = UE.ESPActorType.e_at_Monster
    if 0 == self.SocketList:Get(i) then
      NavParam.SocketName = "soc_AApoint_chest"
    end
    NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.MuninAiming, self.CurrentUID, NavParam)
    self.MuninCreatedUIDList[#self.MuninCreatedUIDList + 1] = self.CurrentUID
    self.CurrentUID = self.CurrentUID + 1
  end
  if #self.MuninCreatedUIDList > 0 and nil ~= CharacterInfoFacade then
    local IsEmpty = CharacterInfoFacade:GetMuninPreviewActorListIsEmpty()
    if IsEmpty then
      for i = 1, #self.MuninCreatedUIDList do
        NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.MuninAiming, self.MuninCreatedUIDList[i])
      end
      self.MuninCreatedUIDList = {}
    end
  end
end

return s_CSM_NT_NavigationBattleUISystem
