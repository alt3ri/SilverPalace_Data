local s_CSM_M_MapTagUnlock = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_M_MapTagUnlock:OnConstruct()
  self.SubRegionTagCache = {}
  self.ConditionTagCache = {}
  self.LockWhitelistMap = {}
  self.CachePool = _SP.BaseType.SimpleObjectPool:new({})
  self.CachePool:Prepare(6)
end

function s_CSM_M_MapTagUnlock:OnInitialize()
  self.MapSys = self:GetSubModuleOtherSystem("Map")
  self.MapSignSys = self:GetSubModuleOtherSystem("TagSignCache")
  self.GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if self.GlobalEventModule then
    self.Bind_UnlockCond = self.GlobalEventModule:RegisterUnlockConditionChange(self, self.OnUnlockConditionChange)
  end
  self.MapExplorationModule = self:GetOtherSubModule("MapExplorationManger")
  if self.MapExplorationModule then
    self.Bind_SubRegionUnlock = self.MapExplorationModule:BindEnterNewSubRegionDelegate(self, self.OnSubRegionUnlock)
  end
end

function s_CSM_M_MapTagUnlock:OnUnInitialize()
  if self.Bind_SubRegionUnlock then
    self.MapExplorationModule:UnBindEnterNewSubRegionDelegate(self.Bind_SubRegionUnlock)
  end
  if self.Bind_UnlockCond then
    self.GlobalEventModule:UnregisterUnlockConditionChange(self.Bind_UnlockCond)
  end
end

function s_CSM_M_MapTagUnlock:IsTagUnlockByTagInfo(TagInfo)
  if not TagInfo then
    return false
  end
  if self.LockWhitelistMap[TagInfo.TagSign] then
    return true
  end
  return self:IsTagUnlockByCondition(TagInfo.TagType, TagInfo.SubRegionID, TagInfo.UnlockCondition)
end

function s_CSM_M_MapTagUnlock:IsTagUnlockByParam(TagType, TagParam)
  if self.LockWhitelistMap[TagParam.TagSign] then
    return true
  end
  return self:IsTagUnlockByCondition(TagType, TagParam.SubRegionID, TagParam.UnlockCondition)
end

function s_CSM_M_MapTagUnlock:IsTagUnlockByCondition(TagType, SubRegionID, UnlockConditionID)
  local bRegionUnlock = self:IsRegionUnlock(TagType, SubRegionID)
  local bConditionUnlock = self:IsConditionUnlock(UnlockConditionID)
  return bConditionUnlock and bRegionUnlock
end

function s_CSM_M_MapTagUnlock:IsRegionUnlock(TagType, SubRegionID)
  if not SubRegionID then
    return true
  end
  if not self.MapExplorationModule then
    return true
  end
  local TagCfg = self.MapSys:GetTagTypeConfig(TagType)
  if not TagCfg or not TagCfg.bRegionUnlock then
    return true
  end
  return self.MapExplorationModule:IsSubRegionUnLock(SubRegionID)
end

function s_CSM_M_MapTagUnlock:IsConditionUnlock(UnlockCondition)
  if not UnlockCondition then
    return true
  end
  if not self.GlobalEventModule then
    return true
  end
  if self.GlobalEventModule:IsUnlockConditionReached(UnlockCondition) then
    return true
  end
  return false
end

function s_CSM_M_MapTagUnlock:SetTagToWaitRegionUnlock(TagInfo)
  if not TagInfo.SubRegionID then
    return true
  end
  local SubRegionID = TagInfo.SubRegionID
  if not self.SubRegionTagCache[SubRegionID] then
    self.SubRegionTagCache[SubRegionID] = self.CachePool:PopObject()
  end
  self.SubRegionTagCache[SubRegionID][TagInfo.TagSign] = true
end

function s_CSM_M_MapTagUnlock:SetTagToWaitConditionUnlock(TagInfo)
  if not TagInfo.UnlockCondition then
    return
  end
  local ConditionID = TagInfo.UnlockCondition
  if not self.ConditionTagCache[ConditionID] then
    self.ConditionTagCache[ConditionID] = self.CachePool:PopObject()
  end
  self.ConditionTagCache[ConditionID][TagInfo.TagSign] = true
end

function s_CSM_M_MapTagUnlock:RemoveTagFromWaitUnlock(TagInfo)
  if TagInfo.UnlockCondition and self.ConditionTagCache[TagInfo.UnlockCondition] then
    local Cache = self.ConditionTagCache[TagInfo.UnlockCondition][TagInfo.TagSign]
    if Cache then
      self.ConditionTagCache[TagInfo.UnlockCondition][TagInfo.TagSign] = nil
    end
  end
  if TagInfo.SubRegionID and self.SubRegionTagCache[TagInfo.SubRegionID] then
    local Cache = self.SubRegionTagCache[TagInfo.SubRegionID][TagInfo.TagSign]
    if Cache then
      self.SubRegionTagCache[TagInfo.SubRegionID][TagInfo.TagSign] = nil
    end
  end
end

function s_CSM_M_MapTagUnlock:OnUnlockConditionChange(ConditionID, bFinish)
  if not bFinish then
    return
  end
  local TagSignMap = self.ConditionTagCache[ConditionID]
  if not TagSignMap then
    return
  end
  self:CheckUpdateTagsUnlock(TagSignMap)
  self.ConditionTagCache[ConditionID] = nil
  self.CachePool:PushObject(TagSignMap)
end

function s_CSM_M_MapTagUnlock:CheckUpdateTagsUnlock(TagSignMap)
  local TagInfo
  local bHasUnlock = false
  for TagSign, _ in pairs(TagSignMap) do
    TagInfo = self.MapSys:GetTagInfoByUnique(TagSign)
    if TagInfo and self:IsTagUnlockByTagInfo(TagInfo) then
      TagInfo.bUnlock = true
      bHasUnlock = true
    end
  end
  if bHasUnlock then
    self.MapSys.bNeedUpdate = true
  end
end

function s_CSM_M_MapTagUnlock:OnSubRegionUnlock(NewSubRegionID)
  local TagSignMap = self.SubRegionTagCache[NewSubRegionID]
  if not TagSignMap then
    return
  end
  self:CheckUpdateTagsUnlock(TagSignMap)
  self.SubRegionTagCache[NewSubRegionID] = nil
  self.CachePool:PushObject(TagSignMap)
end

function s_CSM_M_MapTagUnlock:SetTagLockWhitelist(WorldID, TagType, TagID)
  local TagSign = self.MapSignSys:GetTagSign(WorldID, TagType, TagID)
  self.LockWhitelistMap[TagSign] = true
end

function s_CSM_M_MapTagUnlock:RemoveTagLockWhitelist(WorldID, TagType, TagID)
  local TagSign = self.MapSignSys:GetTagSign(WorldID, TagType, TagID)
  self.LockWhitelistMap[TagSign] = nil
end

function s_CSM_M_MapTagUnlock:IsTagInLockWhitelist(WorldID, TagType, TagID)
  local TagSign = self.MapSignSys:GetTagSign(WorldID, TagType, TagID)
  return self.LockWhitelistMap[TagSign] == true
end

function s_CSM_M_MapTagUnlock:ClearTagLockWhitelist()
  _SP.SPUtil.ResetTable(self.LockWhitelistMap)
end

function s_CSM_M_MapTagUnlock:IsTagUnlockCanShow(TagInfo)
  if self.LockWhitelistMap[TagInfo.TagSign] then
    return true
  end
  return TagInfo.bUnlock
end

return s_CSM_M_MapTagUnlock
