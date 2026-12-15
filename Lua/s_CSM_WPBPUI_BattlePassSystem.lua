local s_CSM_WPBPUI_BattlePassSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WPBPUI_BattlePassSystem:OnConstruct(waitingList)
  self.AudioIdTab = {14042, 14297}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
end

function s_CSM_WPBPUI_BattlePassSystem:OnInitialize(waitingList)
  self:InitTbl()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterBattlePassUI,
    AudioID = 0,
    WidgetName = "UMG_WPUI_BattlePass_Main"
  })
end

function s_CSM_WPBPUI_BattlePassSystem:OnUnInitialize()
  if self.BattlePassModule and self.UpdateHandle then
    self.BattlePassModule:UnregisterBattlePassDataUpdate(self.UpdateHandle)
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
  _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedEventID)
end

function s_CSM_WPBPUI_BattlePassSystem:OnDisConnected()
  _SP.Logger.Log("s_CSM_WPBPUI_BattlePassSystem:OnDisConnected")
  self:TryExitSystem()
end

function s_CSM_WPBPUI_BattlePassSystem:OnSystemFunctionActive(Params)
  self.UIPanelLua = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_BattlePass_Main")
  self.UIPanelLua:OpenSelfWidget()
end

function s_CSM_WPBPUI_BattlePassSystem:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_WPBPUI_BattlePassSystem:InitTbl()
  self.BattlePassID = 1001
  self.BattlePassModule = self:GetOtherSubModule("BattlePass")
  if self.BattlePassModule then
    self.UpdateHandle = self.BattlePassModule:RegisterBattlePassDataUpdate(self, self.RefreshList)
  else
    _SP.Logger.LogWarn("s_CSM_WPBPUI_BattlePassSystem: OnInitialize() BattlePassModule is nil")
  end
  self:UpdateBPData()
end

function s_CSM_WPBPUI_BattlePassSystem:GetExp()
  return self.Exp
end

function s_CSM_WPBPUI_BattlePassSystem:GetMaxExp()
  return self.MaxExp
end

function s_CSM_WPBPUI_BattlePassSystem:GetNowLevel()
  return self.NowLevel
end

function s_CSM_WPBPUI_BattlePassSystem:GetRewardLevel()
  return self.RewardLevel
end

function s_CSM_WPBPUI_BattlePassSystem:GetMaxLevel()
  return self.MaxLevel
end

function s_CSM_WPBPUI_BattlePassSystem:GetBattlePassTbl()
  return self.BattlePassTbl
end

function s_CSM_WPBPUI_BattlePassSystem:GetbIsMaxLevel()
  return self.bIsMaxLevel
end

function s_CSM_WPBPUI_BattlePassSystem:UpdateBPData()
  self.Exp = self.BattlePassModule:GetBattlePassLevelExp(self.BattlePassID)
  self.MaxExp = self.BattlePassModule:GetBattlePassLevelTotalExp(self.BattlePassID)
  self.NowLevel = self.BattlePassModule:GetBattlePassLevel(self.BattlePassID)
  self.RewardLevel = self.BattlePassModule:GetBattlePassClaimedRewardLevel(self.BattlePassID)
  self.MaxLevel = self.BattlePassModule:GetBattlePassMaxLevel(self.BattlePassID)
  self.bIsMaxLevel = self.MaxLevel == self.NowLevel
  self.BattlePassTbl = {}
  local BattlePassTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BattlePassLevel)
  if BattlePassTable then
    for _, v in pairs(BattlePassTable) do
      if v.BP == self.BattlePassID then
        local Temp = {}
        local ItemArray = _SP.SPUtil.split(v.Award[1], "=")
        Temp.ItemID = tonumber(ItemArray[1])
        Temp.ItemNum = tonumber(ItemArray[2])
        Temp.bIsReward = self.RewardLevel >= v.Level
        Temp.Level = v.Level
        self.BattlePassTbl[#self.BattlePassTbl + 1] = Temp
      end
    end
  else
    _SP.Logger.LogWarn("s_CSM_BP_BattlePass:GetBattlePassLevelTotalExp P_BattlePassLevel not found")
  end
  table.sort(self.BattlePassTbl, function(a, b)
    return a.Level < b.Level
  end)
end

function s_CSM_WPBPUI_BattlePassSystem:RefreshList()
  self:UpdateBPData()
  local MainUI = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_BattlePass_Main")
  MainUI:UpdateBPData()
  MainUI:RefreshList()
end

function s_CSM_WPBPUI_BattlePassSystem:RequestReward()
  self.BattlePassModule:RequestClaimBattlePassReward(self.BattlePassID, self, self.RequestRewardCallBack)
end

function s_CSM_WPBPUI_BattlePassSystem:RequestRewardCallBack(Params)
  local RewardTbl = {}
  for k, v in pairs(Params.RewardList or {}) do
    RewardTbl[#RewardTbl + 1] = {
      id = v.item_id,
      num = v.item_num
    }
  end
  self:TryRemoveBattleReward()
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController and #RewardTbl > 0 then
    SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", RewardTbl, "ObtainItemsUI", {
      DependentGroups = {
        "WantedPosterBattlePassUI"
      }
    })
  end
end

function s_CSM_WPBPUI_BattlePassSystem:TryRemoveBattleReward()
  local redDotUIModule = self:GetOtherSubModule("RedDotUI")
  if redDotUIModule then
    local redDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_BattleReward
    redDotUIModule:MarkDynamicRedDotRead(redDotType, {
      self.BattlePassID
    })
  end
end

function s_CSM_WPBPUI_BattlePassSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_WPBPUI_BattlePassSystem:OnActive()
end

function s_CSM_WPBPUI_BattlePassSystem:OnClear(waitingList)
end

return s_CSM_WPBPUI_BattlePassSystem
