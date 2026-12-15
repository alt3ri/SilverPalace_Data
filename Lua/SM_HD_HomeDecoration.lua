local SM_HD_HomeDecoration = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_HD_HomeDecoration.SubModuleConfig = _SP.MakeClass("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/SMC_HD_HomeDecoration"):New()
SM_HD_HomeDecoration.SystemListConfig = _SP.MakeClass("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/SL_HD_HomeDecoration"):New()

function SM_HD_HomeDecoration:OnInitialize(MainModuleConfig)
  self.HomeDecorationSystem = self:GetSubModuleSystem("HomeDecoration")
  if self.HomeDecorationSystem ~= nil then
    self.OnLoadStateChanged = self.HomeDecorationSystem.OnLoadStateChanged
  end
end

function SM_HD_HomeDecoration:OnUnInitialize()
  self.HomeDecorationSystem = nil
  self.OnLoadStateChanged = nil
end

function SM_HD_HomeDecoration:NeedAutoTickSystem()
  return true
end

function SM_HD_HomeDecoration:GetLoadState()
  if self.HomeDecorationSystem == nil then
    return self.SubModuleConfig.LoadState.Idle
  end
  return self.HomeDecorationSystem:GetLoadState()
end

function SM_HD_HomeDecoration:InitializeMap(InitializeData)
  if self.HomeDecorationSystem == nil then
    _SP.Logger.LogError("[HomeDecoration] InitializeMap failed: system is not ready")
    return false
  end
  return self.HomeDecorationSystem:InitializeMap(InitializeData) == true
end

function SM_HD_HomeDecoration:SetInviteAIDecorationItem(DecorationItemID)
  if self.HomeDecorationSystem == nil then
    _SP.Logger.LogError(string.format("[HomeDecoration] SetInviteAIDecorationItem failed: system is not ready, DecorationItemID=%s", tostring(DecorationItemID)))
    return false
  end
  return self.HomeDecorationSystem:SetInviteAIDecorationItem(DecorationItemID) == true
end

function SM_HD_HomeDecoration:RemoveInviteAIDecorationItem(DecorationItemID)
  if self.HomeDecorationSystem == nil then
    return false
  end
  return self.HomeDecorationSystem:RemoveInviteAIDecorationItem(DecorationItemID) == true
end

function SM_HD_HomeDecoration:ReplaceDecorationItem(PositionID, DecorationItemID)
  if self.HomeDecorationSystem == nil then
    _SP.Logger.LogError(string.format("[HomeDecoration] ReplaceDecorationItem failed: system is not ready, PositionID=%s", tostring(PositionID)))
    return false
  end
  return self.HomeDecorationSystem:ReplaceDecorationItem(PositionID, DecorationItemID) == true
end

function SM_HD_HomeDecoration:ReplacePreviewDecorationItem(PositionID, SlotPath, DecorationItemID)
  if self.HomeDecorationSystem == nil then
    return false
  end
  return self.HomeDecorationSystem:ReplacePreviewDecorationItem(PositionID, SlotPath, DecorationItemID) == true
end

function SM_HD_HomeDecoration:IsInteractingObjectDisabled(InteractingObjectInstanceID)
  if self.HomeDecorationSystem == nil then
    return false
  end
  return self.HomeDecorationSystem:IsInteractingObjectDisabled(InteractingObjectInstanceID)
end

function SM_HD_HomeDecoration:SetAttachmentContent(SlotID, DecorationItemID, ContainerSlotID, AttachmentItemID)
  local Slot = type(SlotID) == "number" and self.HomeDecorationSystem and self.HomeDecorationSystem.SlotInstances[SlotID] or nil
  local CurrentDecorationItemID = Slot and Slot:GetCurrentDecorationItemID() or 0
  local bDecorationItemMatched = nil ~= Slot and type(DecorationItemID) == "number" and DecorationItemID > 0 and CurrentDecorationItemID == DecorationItemID
  local SoftDecorationInstance = bDecorationItemMatched and Slot:GetCurrentSpawnRoute() == self.SubModuleConfig.SpawnRoute.Soft and Slot.CurrentHandle or nil
  if nil == SoftDecorationInstance then
    _SP.Logger.LogError(string.format("[HomeDecoration] SM_HD_HomeDecoration=>SetAttachmentContent, soft decoration instance unavailable, SlotID=%s, DecorationItemID=%s, CurrentDecorationItemID=%s", tostring(SlotID), tostring(DecorationItemID), tostring(CurrentDecorationItemID)))
    return false
  end
  local ConfigData = self.HomeDecorationSystem and self.HomeDecorationSystem.ConfigData
  local AttachmentID = tonumber(AttachmentItemID) or 0
  local SlotIndex = ConfigData and ConfigData:ResolveContainerSlotIndex(ContainerSlotID) or nil
  local BPClassPath = AttachmentID > 0 and ConfigData and ConfigData:ResolveAttachmentActorClassPath(AttachmentID) or ""
  local bAccepted = self.HomeDecorationSystem:UpdateAttachmentModelForSlot(SlotID, DecorationItemID, SlotIndex or 0, AttachmentID, BPClassPath or "")
  return bAccepted
end

function SM_HD_HomeDecoration:SetRuntimeAttachmentContent(SlotID, ContainerSlotID, AttachmentItemID)
  if self.HomeDecorationSystem == nil then
    return false
  end
  return self.HomeDecorationSystem:SetRuntimeAttachmentContent(SlotID, ContainerSlotID, AttachmentItemID) == true
end

function SM_HD_HomeDecoration:SetSlotActorVisibility(SlotID, bVisible)
  if self.HomeDecorationSystem == nil then
    return false
  end
  return self.HomeDecorationSystem:SetSlotActorVisibility(SlotID, bVisible) == true
end

function SM_HD_HomeDecoration:SetSlotActorOutline(SlotID, bEnable)
  if self.HomeDecorationSystem == nil then
    return false
  end
  return self.HomeDecorationSystem:SetSlotActorOutline(SlotID, bEnable) == true
end

function SM_HD_HomeDecoration:PlayGScenario(SlotID, DecorationItemID, ScenarioID, SkinID, bHideSlotActor)
  if self.HomeDecorationSystem == nil then
    return nil
  end
  return self.HomeDecorationSystem:PlayGScenario(SlotID, DecorationItemID, ScenarioID, SkinID, bHideSlotActor)
end

function SM_HD_HomeDecoration:EnterRuntimeEditState()
  local bAccepted = false
  if self.HomeDecorationSystem ~= nil then
    bAccepted = self.HomeDecorationSystem:EnterRuntimeEditState() == true
  end
  return bAccepted
end

function SM_HD_HomeDecoration:ExitRuntimeEditState()
  local bAccepted = false
  if self.HomeDecorationSystem ~= nil then
    bAccepted = self.HomeDecorationSystem:ExitRuntimeEditState() == true
  end
  return bAccepted
end

function SM_HD_HomeDecoration:IsRuntimeEditState()
  if self.HomeDecorationSystem == nil then
    return false
  end
  return self.HomeDecorationSystem:IsRuntimeEditState() == true
end

function SM_HD_HomeDecoration:GetCurrentConfigID()
  if self.HomeDecorationSystem == nil then
    return 0
  end
  return self.HomeDecorationSystem.CurrentConfigID or 0
end

function SM_HD_HomeDecoration:GetSlotHardDecorationID(SlotID)
  if self.HomeDecorationSystem == nil then
    return 0
  end
  return self.HomeDecorationSystem:GetSlotHardDecorationID(SlotID) or 0
end

function SM_HD_HomeDecoration:GetAIButlerSlotTransform()
  if self.HomeDecorationSystem == nil then
    return nil
  end
  return self.HomeDecorationSystem:GetAIButlerSlotTransform()
end

return SM_HD_HomeDecoration
