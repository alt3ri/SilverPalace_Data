local s_CSM_DUID_DungeonUIDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DUID_DungeonUIDispatcher:OnConstruct(waitingList)
  self.CurAbyssInfo = {}
  self.MultiCastDelegate_OnAbyssTargetFailed = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_DUID_DungeonUIDispatcher:OnInitialize(waitingList)
  self.AbyssFailedTargetIDMap = {}
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  if self.DungeonModule then
    self.OnAbyssTargetFailedHandle = self.DungeonModule:RegisterAbyssTargetFailed(self, self.OnAbyssTargetFailed)
  end
  self.BattleFieldSubModule = self:GetOtherSubModule("BattleFieldModule")
  self.ParentSubModule:RegisterEvent(self.ParentSubModule.EventEnum.SetDungeonCountDownTime, self, self.SetCountdownText)
  self.ParentSubModule:RegisterEvent(self.ParentSubModule.EventEnum.SetDungeonCountDownTimeVisibility, self, self.SetCountdownVisibility)
  self:InitCountdownController()
end

function s_CSM_DUID_DungeonUIDispatcher:OnUnInitialize()
  if self.DungeonModule then
    self.DungeonModule:UnRegisterAbyssTargetFailed(self.OnAbyssTargetFailedHandle)
  end
  self.ParentSubModule:UnRegisterEvent(self.ParentSubModule.EventEnum.SetDungeonCountDownTime)
  self.ParentSubModule:UnRegisterEvent(self.ParentSubModule.EventEnum.SetDungeonCountDownTimeVisibility)
  if self.CountDownController then
    self.CountDownController:Release()
  end
  self.CountDownController = nil
  self.bCountdownActivatePending = false
end

function s_CSM_DUID_DungeonUIDispatcher:OnInitializeNetworkData(waitingList)
end

function s_CSM_DUID_DungeonUIDispatcher:OnActive()
  self:InitAbyssInfo()
end

function s_CSM_DUID_DungeonUIDispatcher:OnClear(waitingList)
end

function s_CSM_DUID_DungeonUIDispatcher:GetCurBattleMonsterNum()
  return self:GetKilledMonsterNumOfCurrentBattleLevel(), self:GetMonsterNumOfCurrentBattleLevel()
end

function s_CSM_DUID_DungeonUIDispatcher:UpdateDungeonTargetTextParam(KilledMonsterNum, TotalMonsterNum)
end

function s_CSM_DUID_DungeonUIDispatcher:InitAbyssInfo()
  if not self.DungeonModule or not self.DungeonModule:IsAbyssType() then
    return
  end
  local LayerID = 0
  local P_AbyssLayerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable) or {}
  local RoomIDList = {}
  local AbyssID, LayerIndex, RoomIndex = self.DungeonModule:GetCurrentAbyssInfo()
  for TempLayerID, Config in pairs(P_AbyssLayerTable) do
    if AbyssID == Config.AbyssID and LayerIndex == Config.LayerIndex then
      LayerID = TempLayerID
      RoomIDList = Config.RoomID
      break
    end
  end
  local MaxLayerIndex = 0
  for _, Config in pairs(P_AbyssLayerTable) do
    if Config.AbyssID == AbyssID then
      MaxLayerIndex = math.max(MaxLayerIndex, Config.LayerIndex)
    end
  end
  self.CurAbyssInfo = {
    AbyssID = AbyssID,
    LayerID = LayerID,
    LayerIndex = LayerIndex,
    MaxLayerIndex = MaxLayerIndex,
    RoomIDList = RoomIDList
  }
end

function s_CSM_DUID_DungeonUIDispatcher:GetCurAbyssInfo()
  if not self.DungeonModule then
    return nil
  end
  if not self.DungeonModule:IsAbyssType() then
    _SP.Logger.LogWarn("[DungeonUIDispatcher] s_CSM_DUID_DungeonUIDispatcher:GetCurAbyssInfo - CurBattle is not AbyssType")
    return nil
  end
  return self.CurAbyssInfo
end

function s_CSM_DUID_DungeonUIDispatcher:IsAbyssLastLayer()
  if not self.CurAbyssInfo or not self.CurAbyssInfo.LayerIndex then
    return false
  end
  return self.CurAbyssInfo.LayerIndex == self.CurAbyssInfo.MaxLayerIndex
end

function s_CSM_DUID_DungeonUIDispatcher:GetCurAbyssRoomInfo()
  local RoomInfo = {
    RoomID = 0,
    RoomIndex = 0,
    MaxRoomIndex = 0
  }
  if not self.DungeonModule then
    _SP.Logger.LogWarn("[DungeonUIDispatcher] s_CSM_DUID_DungeonUIDispatcher:GetCurAbyssRoomInfo - DungeonModule is nil")
    return RoomInfo
  end
  local AbyssID, LayerIndex, RoomIndex = self.DungeonModule:GetCurrentAbyssInfo()
  RoomInfo.RoomID = self.CurAbyssInfo.RoomIDList[RoomIndex]
  RoomInfo.RoomIndex = RoomIndex
  RoomInfo.MaxRoomIndex = #self.CurAbyssInfo.RoomIDList
  return RoomInfo
end

function s_CSM_DUID_DungeonUIDispatcher:GetCurAbyssLayerID()
  return self.CurAbyssInfo.LayerID
end

function s_CSM_DUID_DungeonUIDispatcher:GetCurAbyssRoomID()
  if not self.DungeonModule then
    return 0
  end
  local AbyssID, LayerIndex, RoomIndex = self.DungeonModule:GetCurrentAbyssInfo()
  return self.CurAbyssInfo.RoomIDList[RoomIndex]
end

function s_CSM_DUID_DungeonUIDispatcher:OnAbyssTargetFailed(TargetID)
  _SP.Logger.Log("[DungeonUIDispatcher] s_CSM_DUID_DungeonUIDispatcher:OnAbyssTargetFailed - TargetID:%s", TargetID)
  self.AbyssFailedTargetIDMap[TargetID] = true
  self.MultiCastDelegate_OnAbyssTargetFailed:Broadcast(TargetID)
end

function s_CSM_DUID_DungeonUIDispatcher:GetCurAbyssTargetInfoList()
  local CurLayerID = self:GetCurAbyssLayerID()
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable, CurLayerID)
  if not Config or not Config.TargetTasks then
    return {}
  end
  local TargetInfoList = {}
  for _, TargetID in pairs(Config.TargetTasks) do
    local TargetConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssTargetTaskTable, TargetID)
    if TargetConfig and TargetConfig.Desc then
      local TargetInfo = {}
      TargetInfo.ID = TargetID
      TargetInfo.Desc = TargetConfig.Desc
      TargetInfo.bFailed = self.AbyssFailedTargetIDMap[TargetID] or false
      TargetInfoList[#TargetInfoList + 1] = TargetInfo
    end
  end
  return TargetInfoList
end

function s_CSM_DUID_DungeonUIDispatcher:IsCharacterTutorialUIMode()
  return self.bCharacterTutorialUIMode or false
end

function s_CSM_DUID_DungeonUIDispatcher:SetCharacterTutorialUIMode(bActive)
  self.bCharacterTutorialUIMode = bActive or false
end

function s_CSM_DUID_DungeonUIDispatcher:GetMonsterNumOfCurrentBattleLevel()
  if self.BattleFieldSubModule then
    return self.BattleFieldSubModule:GetMonsterNumOfCurrentBattleLevel()
  end
  return 0
end

function s_CSM_DUID_DungeonUIDispatcher:GetKilledMonsterNumOfCurrentBattleLevel()
  if self.BattleFieldSubModule then
    return self.BattleFieldSubModule:GetKilledMonsterNumOfCurrentBattleLevel()
  end
  return 0
end

function s_CSM_DUID_DungeonUIDispatcher:InitCountdownController()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.CountDownController = CommonUISubModule:GetCountdownController("c_UMG_Dungeon_Main", 10)
  end
end

function s_CSM_DUID_DungeonUIDispatcher:SetCountdownText(LastTime)
  if self.CountDownController then
    self.CountDownController:SetTime(LastTime)
    if self.bCountdownActivatePending and LastTime then
      self.bCountdownActivatePending = false
      self.CountDownController:Activate()
    end
  end
end

function s_CSM_DUID_DungeonUIDispatcher:SetCountdownVisibility(IsShow)
  _SP.Logger.LogFormat("[DungeonUIDispatcher] s_CSM_DUID_DungeonUIDispatcher:SetCountdownVisibility - IsShow:%s", IsShow)
  self.bCountdownActivatePending = false
  if not self.CountDownController then
    return
  end
  if self:IsCharacterTutorialUIMode() then
    self.CountDownController:DeActivate()
    return
  end
  if IsShow then
    self.bCountdownActivatePending = true
  else
    self.CountDownController:DeActivate()
  end
end

return s_CSM_DUID_DungeonUIDispatcher
