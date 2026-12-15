local Count = require("Global.GlobalSystem.BattleGenericIDSystem.g_BattleGenericIDSystem").Count
local s_BW_BWET_BigWorldEnemyTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_BWET_BigWorldEnemyTrack:OnConstruct(waitingList)
  self.GoTrackType = _SP.DataManager.DataEnumTypeConfig.GoTrackType.BigWorldEnemy
  self.NavType = _SP.DataManager.DataEnumTypeConfig.NavType.BigWorldEnemy
  self.MapTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.BigWorldEnemy
  self.MonsterNavGroupToNavMap = {}
  self.PatrolMonsterToNavMap = {}
  self.NpcFlowToNavMap = {}
  self.SaveSettingID = 1100
  self.MonsterNavGroupContainMonsterMap = {}
  self.CurTrackMonsterNavID = nil
  self.CurTrackMonsterNavGroupIDMap = {}
  self.CurBigWorldEnemyInfoMap = {}
  self:InitConfig()
  self.bClearMonster = false
  self.OnBigWorldEnemyCountChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBigWorldEnemyTrackChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_BWET_BigWorldEnemyTrack:OnInitialize(waitingList)
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  self.NavigationModule = self:GetOtherSubModule("NavigationSubModule")
  self.GoTrackModule = self:GetOtherSubModule("GoTrack")
  self.BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.NPCMonsterModule = self:GetOtherSubModule("NPCMonster")
  self.NpcFlowModule = self:GetOtherSubModule("NPCFlow")
  self.CurWorldID = 100
  if self.WorldRegionModule then
    self.CurWorldID = self.WorldRegionModule:GetCurrentWorldID()
  end
  self:InitGoTrackDelegate()
  if self.NPCMonsterModule then
    self.OnPatrolMonsterRefreshHandle = self.NPCMonsterModule:RegisterOnPatrolMonsterRefresh(self, self.OnPatrolMonsterRefresh)
    self.OnPatrolMonsterClusterStateChangedHandle = self.NPCMonsterModule:RegisterOnClusterStateChanged(self, self.OnPatrolMonsterClusterStateChanged)
  end
  if self.NpcFlowModule then
    self.OnNpcFlowMonsterRefreshHandle = self.NpcFlowModule:RegisterOnNpcFlowMonsterRefreshCountChange(self, self.OnNpcFlowMonsterRefresh)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnUnInitialize()
  self:UnitGoTrackDelegate()
  if self.OnPatrolMonsterRefreshHandle then
    self.NPCMonsterModule:UnRegisterOnPatrolMonsterRefresh(self.OnPatrolMonsterRefreshHandle)
    self.OnPatrolMonsterRefreshHandle = nil
  end
  if self.OnPatrolMonsterClusterStateChangedHandle then
    self.NPCMonsterModule:UnRegisterOnClusterStateChanged(self.OnPatrolMonsterClusterStateChangedHandle)
    self.OnPatrolMonsterClusterStateChangedHandle = nil
  end
  if self.OnNpcFlowMonsterRefreshHandle then
    self.NpcFlowModule:UnRegisterOnNpcFlowMonsterRefreshCountChange(self.OnNpcFlowMonsterRefreshHandle)
    self.OnNpcFlowMonsterRefreshHandle = nil
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnActive()
end

function s_BW_BWET_BigWorldEnemyTrack:OnClear()
end

function s_BW_BWET_BigWorldEnemyTrack:InitGoTrackDelegate()
  if not self.GoTrackModule then
    return
  end
  self.GoTrackHandle = self.GoTrackModule:RequestGoTrackHandle(self.GoTrackType)
  if not self.GoTrackHandle then
    _SP.Logger.LogError("s_BW_BWET_BigWorldEnemyTrack:InitGoTrackInfo GoTrackHandle is nil")
    return
  end
  self.GoTrackHandle:AddListenTrackType(self.MapTagType, self.NavType)
  self.GoTrackHandle:RegisterOnPreCheckCanTrack(self, self.OnPreCheckCanTrack)
  self.GoTrackHandle:RegisterOnPrepareTrackData(self, self.OnPrepareTrackData)
  self.GoTrackHandle:RegisterOnAssignTrackTarget(self, self.OnAssignTrackTarget)
  self.GoTrackHandle:RegisterOnStartTrackTarget(self, self.OnStartTrackTarget)
  self.GoTrackHandle:RegisterOnCancelTrackTarget(self, self.OnCancelTrackTarget)
  self.GoTrackHandle:RegisterOnAllTargetFinished(self, self.OnAllTargetFinished)
  self.GoTrackHandle:RegisterOnEndGoTrack(self, self.OnEndGoTrack)
end

function s_BW_BWET_BigWorldEnemyTrack:UnitGoTrackDelegate()
  if self.GoTrackHandle then
    self.GoTrackModule:ReleaseGoTrackHandle(self.GoTrackHandle)
    self.GoTrackHandle = nil
  end
end

function s_BW_BWET_BigWorldEnemyTrack:InitConfig()
  local C_MonsterNavTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterNavTable)
  if C_MonsterNavTable then
    for ID, Config in pairs(C_MonsterNavTable) do
      if Config.PatrolMonsterID and Config.PatrolMonsterID > 0 then
        self.PatrolMonsterToNavMap[Config.PatrolMonsterID] = ID
      elseif Config.NpcFlowID and Config.NpcFlowID > 0 then
        self.NpcFlowToNavMap[Config.NpcFlowID] = ID
      end
      if Config.MonsterNavGroupIDList then
        for _, MonsterNavGroupID in ipairs(Config.MonsterNavGroupIDList) do
          if Config.nav_point then
            if not self.MonsterNavGroupToNavMap[MonsterNavGroupID] then
              self.MonsterNavGroupToNavMap[MonsterNavGroupID] = {}
            end
            table.insert(self.MonsterNavGroupToNavMap[MonsterNavGroupID], ID)
          else
            _SP.Logger.LogWarn("s_BW_BWET_BigWorldEnemyTrack:InitConfig nav_point is nil for ID %s", tostring(ID))
          end
        end
      end
    end
  end
  local C_MonsterNavGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterNavGroupTable)
  if C_MonsterNavGroupTable then
    for ID, Config in pairs(C_MonsterNavGroupTable) do
      self.MonsterNavGroupContainMonsterMap[ID] = {}
      if Config.MonsterArchetypeIDList then
        for _, MonsterArchetypeID in ipairs(Config.MonsterArchetypeIDList) do
          self.MonsterNavGroupContainMonsterMap[ID][MonsterArchetypeID] = true
        end
      end
    end
  end
end

function s_BW_BWET_BigWorldEnemyTrack:AddMonsterNavGroupToMap(MonsterNavGroupIDList)
  if not self.GoTrackHandle or not MonsterNavGroupIDList then
    return
  end
  for _, MonsterNavGroupID in ipairs(MonsterNavGroupIDList) do
    local MonsterNavIDList = self.MonsterNavGroupToNavMap[MonsterNavGroupID]
    if MonsterNavIDList then
      for _, MonsterNavID in ipairs(MonsterNavIDList) do
        self:AddMonsterNavToMap(MonsterNavID)
      end
    end
  end
end

local TempNavPoint = UE.FVector()

function s_BW_BWET_BigWorldEnemyTrack:AddMonsterNavToMap(MonsterNavID)
  if not self.GoTrackHandle or not MonsterNavID then
    return
  end
  local MonsterNavConfig = self:GetMonsterNavConfig(MonsterNavID)
  local MonsterNavGroupID = self:GetTrackMonsterNavGroupIDByMonsterNavID(MonsterNavID)
  local MonsterNavGroupConfig = self:GetMonsterNavGroupConfig(MonsterNavGroupID)
  if not (MonsterNavConfig and MonsterNavGroupID) or not MonsterNavGroupConfig then
    return
  end
  local bIsPatrolMonster = false
  local PatrolMonsterID = MonsterNavConfig.PatrolMonsterID
  local NpcFlowID = MonsterNavConfig.NpcFlowID
  local bIsValid = false
  if PatrolMonsterID and PatrolMonsterID > 0 then
    bIsPatrolMonster = true
    bIsValid = true
    if not self:IsPatrolMonsterExist(PatrolMonsterID) then
      _SP.Logger.LogFormat("s_BW_BWET_BigWorldEnemyTrack:AddMonsterNavToMap, invalid PatrolMonster %s is not exist ", tostring(PatrolMonsterID))
      return
    end
  elseif NpcFlowID and NpcFlowID > 0 then
    bIsPatrolMonster = false
    bIsValid = true
    if not self:IsNpcFlowExist(NpcFlowID) then
      _SP.Logger.LogFormat("s_BW_BWET_BigWorldEnemyTrack:AddMonsterNavToMap, invalid NpcFlow %s is not exist ", tostring(NpcFlowID))
      return
    end
  end
  if not bIsValid then
    _SP.Logger.LogWarn("s_BW_BWET_BigWorldEnemyTrack:AddMonsterNavToMap Could not find PatrolMonsterID or NpcFlowID for ID %s", tostring(MonsterNavID))
    return
  end
  local NavPointX, NavPointY, NavPointZ
  if bIsPatrolMonster then
    local Valid, PatrolMonsterPosX, PatrolMonsterPosY, PatrolMonsterPosZ = self:GetPatrolMonsterPos(PatrolMonsterID)
    if Valid then
      NavPointX = PatrolMonsterPosX
      NavPointY = PatrolMonsterPosY
      NavPointZ = PatrolMonsterPosZ
    end
  elseif MonsterNavConfig.nav_point then
    NavPointX = MonsterNavConfig.nav_point.x
    NavPointY = MonsterNavConfig.nav_point.y
    NavPointZ = MonsterNavConfig.nav_point.z
  end
  if NavPointX then
    local MonsterCount = self:GetMonsterCount(MonsterNavID)
    if 0 == MonsterCount then
      _SP.Logger.LogFormat("s_BW_BWET_BigWorldEnemyTrack:AddMonsterNavToMap MonsterCount is 0 for MonsterNavID %s", tostring(MonsterNavID))
      return
    end
    local IconID = self:GetMapIconID(MonsterNavGroupID, bIsPatrolMonster)
    local TrackParam = self.GoTrackHandle:GetTrackParam()
    TrackParam.TargetID = MonsterNavID
    TrackParam.WorldID = self.CurWorldID
    TrackParam.LocationX = NavPointX
    TrackParam.LocationY = NavPointY
    TrackParam.LocationZ = NavPointZ
    TrackParam.IconID = IconID
    TrackParam.SubRegionID = MonsterNavConfig.SubRegionID
    TrackParam.MapTagType = self.MapTagType
    TrackParam.NavType = self.NavType
    local NavRange
    if MonsterNavConfig.NavRange then
      NavRange = MonsterNavConfig.NavRange * 2
    end
    if not TrackParam.SubRegionID then
      if bIsPatrolMonster then
        local PatrolMonsterConfig = self:GetPatrolMonsterConfig(PatrolMonsterID)
        if PatrolMonsterConfig and PatrolMonsterConfig.BlockID then
          TrackParam.SubRegionID = PatrolMonsterConfig.BlockID
        end
      elseif self.NpcFlowModule then
        TrackParam.SubRegionID = self.NpcFlowModule:GetSubRegionIDBySplineID(NpcFlowID)
      end
    end
    if TrackParam.SubRegionID and self.WorldRegionModule then
      TrackParam.WorldID = self.WorldRegionModule:GetWorldID(TrackParam.SubRegionID)
    else
      _SP.Logger.LogWarn("s_BW_BWET_BigWorldEnemyTrack:AddMonsterNavToMap SubRegionID is nil for ID %s", tostring(MonsterNavID))
    end
    TrackParam.NavRange = NavRange
    local BigWorldEnemyInfo = {
      MonsterNavID = MonsterNavID,
      MonsterNavGroupID = MonsterNavGroupID,
      bIsPatrolMonster = bIsPatrolMonster,
      PatrolMonsterID = PatrolMonsterID,
      NpcFlowID = NpcFlowID,
      Count = MonsterCount
    }
    if bIsPatrolMonster then
      BigWorldEnemyInfo.Name = MonsterNavGroupConfig.Name_PatrolMonster
      BigWorldEnemyInfo.Desc = MonsterNavGroupConfig.Desc_PatrolMonster
    else
      BigWorldEnemyInfo.Name = MonsterNavGroupConfig.Name_NpcFlow
      BigWorldEnemyInfo.Desc = MonsterNavGroupConfig.Desc_NpcFlow
    end
    self.CurBigWorldEnemyInfoMap[MonsterNavID] = BigWorldEnemyInfo
    self.GoTrackHandle:SetTrackTarget(TrackParam)
    _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:AddMonsterNavToMap MonsterNavID is", tostring(MonsterNavID))
  else
    _SP.Logger.LogWarn("s_BW_BWET_BigWorldEnemyTrack:AddMonsterNavToMap nav_point is nil for ID %s", tostring(MonsterNavID))
  end
end

function s_BW_BWET_BigWorldEnemyTrack:RemoveMonsterNavFromMap(MonsterNavID)
  if not MonsterNavID or not self.CurBigWorldEnemyInfoMap[MonsterNavID] then
    return
  end
  if self.GoTrackHandle then
    self.GoTrackHandle:FinishTarget(self.MapTagType, MonsterNavID)
  end
  self.CurBigWorldEnemyInfoMap[MonsterNavID] = nil
  _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:RemoveMonsterNavFromMap MonsterNavID is", tostring(MonsterNavID))
end

function s_BW_BWET_BigWorldEnemyTrack:GetTrackMonsterNavGroupIDByMonsterNavID(MonsterNavID)
  if next(self.CurTrackMonsterNavGroupIDMap) == nil then
    return nil
  end
  local MonsterNavConfig = self:GetMonsterNavConfig(MonsterNavID)
  if MonsterNavConfig and MonsterNavConfig.MonsterNavGroupIDList then
    for _, MonsterNavGroupID in ipairs(MonsterNavConfig.MonsterNavGroupIDList) do
      if self.CurTrackMonsterNavGroupIDMap[MonsterNavGroupID] then
        return MonsterNavGroupID
      end
    end
  end
end

function s_BW_BWET_BigWorldEnemyTrack:SetCurTrackMonsterNavID(MonsterNavID)
  if self.CurTrackMonsterNavID == MonsterNavID then
    return
  end
  self.CurTrackMonsterNavID = MonsterNavID
  self.OnBigWorldEnemyTrackChange:Broadcast(self.CurTrackMonsterNavID)
  _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:SetCurTrackMonsterNavID MonsterNavID is", tostring(MonsterNavID))
end

function s_BW_BWET_BigWorldEnemyTrack:ClearTrackMonsterNavGroup()
  self.CurTrackMonsterNavGroupIDMap = {}
  self.CurBigWorldEnemyInfoMap = {}
  self.CurTrackMonsterNavID = nil
  self.bClearMonster = false
  _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:ClearTrackMonsterNavGroup")
end

function s_BW_BWET_BigWorldEnemyTrack:HasAnyMonsterCanTrack(MonsterNavGroupIDList)
  MonsterNavGroupIDList = MonsterNavGroupIDList or {}
  for _, MonsterNavGroupID in ipairs(MonsterNavGroupIDList) do
    local MonsterNavIDList = self.MonsterNavGroupToNavMap[MonsterNavGroupID]
    if MonsterNavIDList then
      for _, MonsterNavID in ipairs(MonsterNavIDList) do
        if self:IsMonsterNavHasMonster(MonsterNavID, MonsterNavGroupIDList) then
          return true
        end
      end
    end
  end
  _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:HasAnyMonsterCanTrack no monster can track,MonsterNavGroupIDList is", table.concat(MonsterNavGroupIDList, ","))
  return false
end

function s_BW_BWET_BigWorldEnemyTrack:IsMonsterNavHasMonster(MonsterNavID, MonsterNavGroupIDList)
  local MonsterNavConfig = self:GetMonsterNavConfig(MonsterNavID)
  if not MonsterNavConfig then
    return false
  end
  local PatrolMonsterID = MonsterNavConfig.PatrolMonsterID
  local NpcFlowID = MonsterNavConfig.NpcFlowID
  if PatrolMonsterID and PatrolMonsterID > 0 then
    if not self:IsPatrolMonsterExist(PatrolMonsterID) then
      return false
    end
    if not self:IsPatrolMonsterHasMonsterNavGroupIDList(PatrolMonsterID, MonsterNavGroupIDList) then
      return false
    end
  elseif NpcFlowID and NpcFlowID > 0 then
    if not self:IsNpcFlowExist(NpcFlowID) then
      return false
    end
    local CurCount, MaxCount = self:GetNpcFlowRefreshCount(NpcFlowID)
    if MaxCount <= CurCount then
      return false
    end
  end
  return true
end

function s_BW_BWET_BigWorldEnemyTrack:OnPreCheckCanTrack(PreCheckContext)
  local bCanTrack = self:HasAnyMonsterCanTrack(PreCheckContext.ExtraParam)
  if not bCanTrack and self.PopupModule then
    self.PopupModule:ShowToastWidgetByID(1012003011)
  end
  PreCheckContext.bCanTrack = bCanTrack
end

function s_BW_BWET_BigWorldEnemyTrack:OnPrepareTrackData(PrepareContext, WaitingList)
  if PrepareContext.ExtraParam and next(PrepareContext.ExtraParam) ~= nil then
    self:SetTrackMonsterNavGroup(PrepareContext.ExtraParam)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnAssignTrackTarget(AssignContext, LastFinishedTagType)
  if not self.GoTrackHandle then
    return
  end
  local NearestTargetID = self.GoTrackHandle:CalcNearestTargetToPlayer(self.MapTagType)
  if NearestTargetID then
    AssignContext:AddAssignTargetID(self.MapTagType, NearestTargetID)
    if self.CurTrackMonsterNavID and self.bClearMonster then
      if self.PopupModule then
        self.PopupModule:ShowToastWidgetByID(1012003010)
      end
      self.bClearMonster = false
    end
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnStartTrackTarget(NavType, TargetID)
  self:SetCurTrackMonsterNavID(TargetID)
  _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:OnStartTrackTarget TargetID is", tostring(TargetID))
end

function s_BW_BWET_BigWorldEnemyTrack:OnCancelTrackTarget(NavType, TargetID)
  if self.CurTrackMonsterNavID ~= TargetID then
    return
  end
  self:SetCurTrackMonsterNavID(nil)
  _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:OnCancelTrackTarget TargetID is", tostring(TargetID))
end

function s_BW_BWET_BigWorldEnemyTrack:OnAllTargetFinished()
  if self.PopupModule then
    self.PopupModule:ShowToastWidgetByID(1012003011)
  end
  _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:OnAllTargetFinished")
end

function s_BW_BWET_BigWorldEnemyTrack:OnEndGoTrack()
  _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:OnEndGoTrack")
  self:ClearTrackMonsterNavGroup()
end

function s_BW_BWET_BigWorldEnemyTrack:OnPatrolMonsterRefresh(PatrolMonsterID, bCreate, bIsStreamCause)
  if not self:IsMonsterNavActive() then
    return
  end
  if bIsStreamCause then
    if not bCreate and not self:IsPatrolMonsterExist(PatrolMonsterID) then
      self:OnPatrolMonsterRemove(PatrolMonsterID)
    end
  elseif not bCreate then
    self:OnPatrolMonsterClear(PatrolMonsterID)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnPatrolMonsterClusterStateChanged(PatrolMonsterID, ClusterType, State, Category)
  if not self:IsMonsterNavActive() or ClusterType ~= UE.ENPCMonsterClusterType.Static then
    return
  end
  if State == UE.EPatrolClusterState.Loaded then
    self:OnPatrolMonsterAdd(PatrolMonsterID)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnPatrolMonsterClear(PatrolMonsterID)
  local MonsterNavID = self.PatrolMonsterToNavMap[PatrolMonsterID]
  if MonsterNavID then
    if MonsterNavID == self.CurTrackMonsterNavID then
      self.bClearMonster = true
    end
    self.OnBigWorldEnemyCountChange:Broadcast(MonsterNavID, 0)
    self:RemoveMonsterNavFromMap(MonsterNavID)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnPatrolMonsterRemove(PatrolMonsterID)
  local MonsterNavID = self.PatrolMonsterToNavMap[PatrolMonsterID]
  if MonsterNavID then
    if MonsterNavID == self.CurTrackMonsterNavID then
      self.bClearMonster = false
      if self.PopupModule then
        self.PopupModule:ShowToastWidgetByID(1012003011)
      end
    end
    self.OnBigWorldEnemyCountChange:Broadcast(MonsterNavID, 0)
    self:RemoveMonsterNavFromMap(MonsterNavID)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnPatrolMonsterAdd(PatrolMonsterID)
  local MonsterNavID = self.PatrolMonsterToNavMap[PatrolMonsterID]
  if MonsterNavID then
    self:AddMonsterNavToMap(MonsterNavID)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:GetPatrolMonsterCount(PatrolMonsterID)
  if not (self.BattleMonsterModule and self.NPCMonsterModule) or not PatrolMonsterID then
    return 0
  end
  local MonsterInstanceIDList = self.NPCMonsterModule:GetMonsterInstanceIDList(PatrolMonsterID) or {}
  local Count = 0
  for _, InstanceID in ipairs(MonsterInstanceIDList) do
    local MonsterArcheTypeID = self.BattleMonsterModule:GetBattleMonsterArcheTypeIDByInstanceID(InstanceID)
    for MonsterNavGroupID, _ in pairs(self.CurTrackMonsterNavGroupIDMap) do
      if self.MonsterNavGroupContainMonsterMap[MonsterNavGroupID] and self.MonsterNavGroupContainMonsterMap[MonsterNavGroupID][MonsterArcheTypeID] then
        Count = Count + 1
        break
      end
    end
  end
  return Count
end

function s_BW_BWET_BigWorldEnemyTrack:IsPatrolMonsterHasMonsterNavGroupIDList(PatrolMonsterID, MonsterNavGroupIDList)
  if not (self.BattleMonsterModule and self.NPCMonsterModule and PatrolMonsterID) or not MonsterNavGroupIDList then
    return false
  end
  local MonsterInstanceIDList = self.NPCMonsterModule:GetMonsterInstanceIDList(PatrolMonsterID) or {}
  for _, InstanceID in ipairs(MonsterInstanceIDList) do
    local MonsterArcheTypeID = self.BattleMonsterModule:GetBattleMonsterArcheTypeIDByInstanceID(InstanceID)
    for _, MonsterNavGroupID in pairs(MonsterNavGroupIDList) do
      if self.MonsterNavGroupContainMonsterMap[MonsterNavGroupID] and self.MonsterNavGroupContainMonsterMap[MonsterNavGroupID][MonsterArcheTypeID] then
        return true
      end
    end
  end
  return false
end

function s_BW_BWET_BigWorldEnemyTrack:IsPatrolMonsterExist(PatrolMonsterID)
  if not PatrolMonsterID or not self.NPCMonsterModule then
    return false
  end
  return self.NPCMonsterModule:IsPatrolMonsterExist(PatrolMonsterID)
end

function s_BW_BWET_BigWorldEnemyTrack:OnNpcFlowMonsterRefresh(NpcFlowID)
  if not self:IsMonsterNavActive() then
    return
  end
  if not self.GoTrackHandle or not self.NpcFlowToNavMap[NpcFlowID] then
    return
  end
  local CurCount, MaxCount = self:GetNpcFlowRefreshCount(NpcFlowID)
  if MaxCount <= CurCount then
    self:OnNpcFlowClear(NpcFlowID)
  end
  local MonsterNavID = self.NpcFlowToNavMap[NpcFlowID]
  if MonsterNavID then
    self.OnBigWorldEnemyCountChange:Broadcast(MonsterNavID, MaxCount - CurCount)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnNpcFlowClear(NpcFlowID)
  local MonsterNavID = self.NpcFlowToNavMap[NpcFlowID]
  if MonsterNavID then
    self:RemoveMonsterNavFromMap(MonsterNavID)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnNpcFlowRemove(NpcFlowID)
  local MonsterNavID = self.NpcFlowToNavMap[NpcFlowID]
  if MonsterNavID then
    self:RemoveMonsterNavFromMap(MonsterNavID)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:OnNpcFlowAdd(NpcFlowID)
  local MonsterNavID = self.NpcFlowToNavMap[NpcFlowID]
  if MonsterNavID then
    self:AddMonsterNavToMap(MonsterNavID)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:GetNpcFlowRefreshCount(NpcFlowID)
  if self.NpcFlowModule then
    local CurCount, MaxCount = self.NpcFlowModule:GetSplineEnemyLimitData(NpcFlowID)
    return CurCount, MaxCount
  end
  return 0, 0
end

function s_BW_BWET_BigWorldEnemyTrack:IsNpcFlowExist(NpcFlowID)
  if not NpcFlowID then
    return false
  end
  if self.NpcFlowModule then
    return self.NpcFlowModule:IsSplineInEnemyLimitMap(NpcFlowID)
  end
  return true
end

function s_BW_BWET_BigWorldEnemyTrack:GetMonsterNavConfig(MonsterNavID)
  if not MonsterNavID then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterNavTable, MonsterNavID)
end

function s_BW_BWET_BigWorldEnemyTrack:GetMonsterNavGroupConfig(MonsterNavGroupID)
  if not MonsterNavGroupID then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterNavGroupTable, MonsterNavGroupID)
end

function s_BW_BWET_BigWorldEnemyTrack:GetPatrolMonsterConfig(PatrolMonsterID)
  if not PatrolMonsterID then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_PatrolMonsterClusterTable, PatrolMonsterID)
end

function s_BW_BWET_BigWorldEnemyTrack:GetPatrolMonsterPos(PatrolMonsterID)
  if not PatrolMonsterID or not self.NPCMonsterModule then
    return false, 0, 0, 0
  end
  local MonsterInfoTransform = self.NPCMonsterModule:GetClusterTransform(PatrolMonsterID)
  if MonsterInfoTransform then
    local Location = MonsterInfoTransform.Translation
    if Location then
      return true, Location.X, Location.Y, Location.Z
    end
  end
  return false, 0, 0, 0
end

function s_BW_BWET_BigWorldEnemyTrack:GetMapIconID(MonsterNavGroupID, bIsPatrolMonster)
  local MonsterNavGroupConfig = self:GetMonsterNavGroupConfig(MonsterNavGroupID)
  if not MonsterNavGroupConfig then
    return nil
  end
  if bIsPatrolMonster then
    return MonsterNavGroupConfig.MapIconID_PatrolMonster
  else
    return MonsterNavGroupConfig.MapIconID_NpcFlow
  end
end

function s_BW_BWET_BigWorldEnemyTrack:GetMonsterCount(MonsterNavID)
  local MonsterNavConfig = self:GetMonsterNavConfig(MonsterNavID)
  if not MonsterNavConfig then
    return 0
  end
  if MonsterNavConfig.PatrolMonsterID then
    return self:GetPatrolMonsterCount(MonsterNavConfig.PatrolMonsterID)
  elseif MonsterNavConfig.NpcFlowID then
    local CurCount, MaxCount = self:GetNpcFlowRefreshCount(MonsterNavConfig.NpcFlowID)
    return MaxCount - CurCount
  end
  return 0
end

function s_BW_BWET_BigWorldEnemyTrack:SetTrackMonsterNavGroup(MonsterNavGroupIDList)
  self:CancelTrackMonsterNavGroup()
  MonsterNavGroupIDList = MonsterNavGroupIDList or {}
  for _, MonsterNavGroupID in ipairs(MonsterNavGroupIDList) do
    self.CurTrackMonsterNavGroupIDMap[MonsterNavGroupID] = true
  end
  if self.GoTrackModule and next(MonsterNavGroupIDList) ~= nil then
    _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:SetTrackMonsterNavGroup", table.concat(MonsterNavGroupIDList, ","))
    self.CurBigWorldEnemyInfoMap = {}
    self:AddMonsterNavGroupToMap(MonsterNavGroupIDList)
  end
end

function s_BW_BWET_BigWorldEnemyTrack:CancelTrackMonsterNavGroup()
  if next(self.CurTrackMonsterNavGroupIDMap) == nil then
    return
  end
  self:ClearTrackMonsterNavGroup()
  _SP.Logger.Log("s_BW_BWET_BigWorldEnemyTrack:CancelTrackMonsterNavGroup")
end

function s_BW_BWET_BigWorldEnemyTrack:IsMonsterNavActive()
  return next(self.CurTrackMonsterNavGroupIDMap) ~= nil
end

function s_BW_BWET_BigWorldEnemyTrack:GetBigWorldEnemyInfoByTagID(TagID)
  if not TagID then
    return nil
  end
  local BigWorldEnemyInfo = self.CurBigWorldEnemyInfoMap[TagID]
  if not BigWorldEnemyInfo then
    return nil
  end
  BigWorldEnemyInfo.Count = self:GetMonsterCount(BigWorldEnemyInfo.MonsterNavID)
  return _SP.SPUtil.MakeDeepConst(BigWorldEnemyInfo)
end

function s_BW_BWET_BigWorldEnemyTrack:GetBigWorldEnemyCountByTagID(TagID)
  local BigWorldEnemyInfo = self.CurBigWorldEnemyInfoMap[TagID]
  if not BigWorldEnemyInfo then
    return 0
  end
  return self:GetMonsterCount(BigWorldEnemyInfo.MonsterNavID)
end

function s_BW_BWET_BigWorldEnemyTrack:GetCurTrackMonsterNavID()
  if not self.CurTrackMonsterNavID then
    return nil
  end
  return self.CurTrackMonsterNavID
end

function s_BW_BWET_BigWorldEnemyTrack:IsBigWorldEnemyTrackingByTagID(TagID)
  if not self.CurTrackMonsterNavID or not TagID then
    return false
  end
  return self.CurTrackMonsterNavID == TagID
end

function s_BW_BWET_BigWorldEnemyTrack:RegisterOnBigWorldEnemyCountChange(LuaObject, Callback, ...)
  return self.OnBigWorldEnemyCountChange:Register(LuaObject, Callback, ...)
end

function s_BW_BWET_BigWorldEnemyTrack:UnRegisterOnBigWorldEnemyCountChange(Handle)
  self.OnBigWorldEnemyCountChange:UnRegister(Handle)
end

function s_BW_BWET_BigWorldEnemyTrack:RegisterOnBigWorldEnemyTrackChange(LuaObject, Callback, ...)
  return self.OnBigWorldEnemyTrackChange:Register(LuaObject, Callback, ...)
end

function s_BW_BWET_BigWorldEnemyTrack:UnRegisterOnBigWorldEnemyTrackChange(Handle)
  self.OnBigWorldEnemyTrackChange:UnRegister(Handle)
end

return s_BW_BWET_BigWorldEnemyTrack
