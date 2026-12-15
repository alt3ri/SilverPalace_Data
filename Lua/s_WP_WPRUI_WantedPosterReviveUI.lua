local s_WP_WPRUI_WantedPosterReviveUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPRUI_WantedPosterReviveUI:OnConstruct(waitingList)
  self.AudioIdTab = {14029}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_WP_WPRUI_WantedPosterReviveUI:OnInitialize(waitingList)
  self.ReviveCount = 0
  self.CharacterIDList = {}
  self.CostType = _SP.DataManager.DataEnumTypeConfig.MoneyType.ThoughtSand
  self.CostTypePath = ""
  local MoneyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MoneyTable)
  if MoneyTable and MoneyTable[self.CostType] then
    self.CostTypePath = MoneyTable[self.CostType].IconPath
  end
  self.ReviveSubModule = self:GetOtherSubModule("WantedPosterRevive")
  if not self.ReviveSubModule then
    _SP.Logger.LogError("s_WP_WPRUI_WantedPosterReviveUI : ReviveSubModule is nil")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_WP_WPRUI_WantedPosterReviveUI : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("s_WP_WPRUI_WantedPosterReviveUI : PlayerDetailSystem is nil")
    return
  end
  self.ReviveUISystemHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterReviveUI)
  if self.ReviveUISystemHandle ~= nil then
    self.ReviveUISystemHandle:RegisterOnSystemFunctionActive(self, self.OnWantedPosterReviveActive)
    self.ReviveUISystemHandle:RegisterOnSystemFunctionDeActive(self, self.OnWantedPosterReviveDeActive)
  end
end

function s_WP_WPRUI_WantedPosterReviveUI:OnInitializeNetworkData(waitingList)
end

function s_WP_WPRUI_WantedPosterReviveUI:OnActive()
end

function s_WP_WPRUI_WantedPosterReviveUI:OnClear(waitingList)
end

function s_WP_WPRUI_WantedPosterReviveUI:OnUnInitialize()
  self.ReviveCount = 0
  self.CharacterIDList = {}
  if self.ReviveUISystemHandle ~= nil then
    self.ReviveUISystemHandle:UnRegisterOnSystemFunctionActive()
    self.ReviveUISystemHandle:UnRegisterOnSystemFunctionDeActive()
    self.ReviveUISystemHandle = nil
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_WP_WPRUI_WantedPosterReviveUI:OnWantedPosterReviveActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self.ParentSubModule:SetReviveUIShow(true)
end

function s_WP_WPRUI_WantedPosterReviveUI:OnWantedPosterReviveDeActive()
  self.ParentSubModule:SetReviveUIShow(false)
end

function s_WP_WPRUI_WantedPosterReviveUI:TryExitSystem()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_WP_WPRUI_WantedPosterReviveUI:GetShopCostTypeAndPath()
  return self.CostType, self.CostTypePath
end

function s_WP_WPRUI_WantedPosterReviveUI:GetReviveCountInfo()
  if self.ReviveSubModule then
    self.ReviveCount = self.ReviveSubModule:GetReviveCount()
  end
  return self.ReviveCount
end

function s_WP_WPRUI_WantedPosterReviveUI:GetReviveCharacterIDInfo()
  if self.ReviveSubModule then
    self.CharacterIDList = self.ReviveSubModule:GetRevivableCharacterIDList()
  end
  table.sort(self.CharacterIDList, function(a, b)
    local RoleBaseInfoA = self.PlayerDetailSystem:GetCharacterBaseInfo(a)
    local RoleBaseInfoB = self.PlayerDetailSystem:GetCharacterBaseInfo(b)
    if RoleBaseInfoA and RoleBaseInfoB then
      local RareTypeA = RoleBaseInfoA.Rare_Type
      local RareTypeB = RoleBaseInfoB.Rare_Type
      local LevelA = RoleBaseInfoA.level
      local LevelB = RoleBaseInfoB.level
      if RareTypeA ~= RareTypeB then
        return RareTypeA > RareTypeB
      end
      if LevelA ~= LevelB then
        return LevelA > LevelB
      end
      return a < b
    end
  end)
  return self.CharacterIDList
end

function s_WP_WPRUI_WantedPosterReviveUI:GetReviveCostMoney(SelectNum)
  local ReviveCount = self:GetReviveCountInfo()
  local CostMoney = 0
  for i = 1, SelectNum do
    local ReviveConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRevive, ReviveCount + i)
    if ReviveConfig then
      CostMoney = CostMoney + ReviveConfig.Type
    end
  end
  return CostMoney
end

function s_WP_WPRUI_WantedPosterReviveUI:ReviveCharacters(CharacterIDs)
  if self.ReviveSubModule then
    self.CharacterIDList = self.ReviveSubModule:RequestRevive(CharacterIDs)
  end
end

return s_WP_WPRUI_WantedPosterReviveUI
