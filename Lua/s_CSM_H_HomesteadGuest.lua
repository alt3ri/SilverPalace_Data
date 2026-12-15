local s_CSM_H_HomesteadGuest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_H_HomesteadGuest:OnConstruct(waitingList)
  self.bHomesteadGuestCameraInit = false
  self.GuestCameraChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_H_HomesteadGuest:OnInitialize(waitingList)
end

function s_CSM_H_HomesteadGuest:OnUnInitialize()
  self:ReleaseHomesteadCamera()
end

function s_CSM_H_HomesteadGuest:OnClear(waitingList)
end

function s_CSM_H_HomesteadGuest:OnActive()
end

function s_CSM_H_HomesteadGuest:RegisterOnGuestCameraChangeDelegate(luaObject, callback, ...)
  return self.GuestCameraChangeDelegate:Register(luaObject, callback, ...)
end

function s_CSM_H_HomesteadGuest:UnRegisterOnGuestCameraChangeDelegate(bindId)
  self.GuestCameraChangeDelegate:UnRegister(bindId)
end

function s_CSM_H_HomesteadGuest:IsGuestCameraInit()
  return self.bHomesteadGuestCameraInit
end

function s_CSM_H_HomesteadGuest:StartInvitationGuest(CharacterID)
  local house_id = self.ParentSubModule:GetCurrentInteriorHouseID() or 0
  local GuestCandidates = self.ParentSubModule:GetHouseAIButlerCandidates(house_id)
  if nil == GuestCandidates or #GuestCandidates <= 0 or #GuestCandidates[1].Slots <= 0 then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadGuest:StartInvitationGuest no guest candidates or slots available for house_id: %d", house_id)
    return
  end
  self:CreateGuestCharacter(GuestCandidates[1].Slots[1].SlotId, CharacterID)
end

function s_CSM_H_HomesteadGuest:InitInvitationGuestCamera()
  local house_id = self.ParentSubModule:GetCurrentInteriorHouseID()
  local GuestCandidates = self.ParentSubModule:GetHouseAIButlerCandidates(house_id)
  if nil == GuestCandidates or #GuestCandidates <= 0 or #GuestCandidates[1].Slots <= 0 then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadGuest:StartInvitationGuest no guest candidates or slots available for house_id: %d", house_id)
    return
  end
  self.ParentSubModule:InitHomesteadCamera()
  self.ParentSubModule:MoveCameraToSlot(GuestCandidates[1].Slots[1].SlotId, true)
  self.bHomesteadGuestCameraInit = true
  self.ParentSubModule:SetCameraIgnoreDitherStateForHomesteadButler(true)
  self.GuestCameraChangeDelegate:Broadcast(true)
end

function s_CSM_H_HomesteadGuest:ReleaseHomesteadCamera()
  if self.bHomesteadGuestCameraInit then
    self.ParentSubModule:ReleaseHomesteadCamera()
    self.bHomesteadGuestCameraInit = false
    self.GuestCameraChangeDelegate:Broadcast(false)
    self.ParentSubModule:SetCameraIgnoreDitherStateForHomesteadButler(false)
  end
end

function s_CSM_H_HomesteadGuest:ClearGuestCharacter()
  local house_id = self.ParentSubModule:GetCurrentInteriorHouseID()
  local GuestCandidates = self.ParentSubModule:GetHouseAIButlerCandidates(house_id)
  if nil == GuestCandidates or #GuestCandidates <= 0 or #GuestCandidates[1].Slots <= 0 then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadGuest:ClearGuestCharacter no guest candidates or slots available for house_id: %d", house_id)
    return
  end
  local HomeDecorationModule = self.ParentSubModule:GetOtherSubModule("HomeDecoration")
  if HomeDecorationModule then
    HomeDecorationModule:ReplaceDecorationItem(GuestCandidates[1].Slots[1].SlotId, nil)
  end
end

function s_CSM_H_HomesteadGuest:CreateGuestCharacter(SlotID, CharacterID)
  local HomeDecorationModule = self.ParentSubModule:GetOtherSubModule("HomeDecoration")
  if nil == HomeDecorationModule then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadGuest:CreateGuestCharacter HomeDecoration nil for SlotID:%d,CharacterID:%d", SlotID, CharacterID)
    return
  end
  local characterHomeDecorationItemID = self.ParentSubModule:GetHomeDecorationItemIDByCharacterID(CharacterID)
  if nil == characterHomeDecorationItemID then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadGuest:CreateGuestCharacter characterConfig nil for SlotID:%d,CharacterID:%d", SlotID, CharacterID)
    return
  end
  HomeDecorationModule:ReplaceDecorationItem(SlotID, characterHomeDecorationItemID)
end

function s_CSM_H_HomesteadGuest:SetCharacterInviteAIDecorationItem(CharacterID)
  local HomeDecorationModule = self.ParentSubModule:GetOtherSubModule("HomeDecoration")
  if nil == HomeDecorationModule then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadGuest:SetCharacterInviteAIDecorationItem HomeDecoration nil for CharacterID:%d", CharacterID)
    return
  end
  local characterHomeDecorationItemID = self.ParentSubModule:GetHomeDecorationItemIDByCharacterID(CharacterID)
  if nil == characterHomeDecorationItemID then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadGuest:SetCharacterInviteAIDecorationItem characterConfig nil for CharacterID:%d", CharacterID)
    return
  end
  HomeDecorationModule:SetInviteAIDecorationItem(characterHomeDecorationItemID)
end

function s_CSM_H_HomesteadGuest:RemoveCharacterInviteAIDecorationItem(CharacterID)
  local HomeDecorationModule = self.ParentSubModule:GetOtherSubModule("HomeDecoration")
  if nil == HomeDecorationModule then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadGuest:SetCharacterInviteAIDecorationItem HomeDecoration nil for CharacterID:%d", CharacterID)
    return
  end
  local characterHomeDecorationItemID = self.ParentSubModule:GetHomeDecorationItemIDByCharacterID(CharacterID)
  if nil == characterHomeDecorationItemID then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadGuest:SetCharacterInviteAIDecorationItem characterConfig nil for CharacterID:%d", CharacterID)
    return
  end
  HomeDecorationModule:RemoveInviteAIDecorationItem(characterHomeDecorationItemID)
end

function s_CSM_H_HomesteadGuest:SetHomesteadButlerNPCIconVisible(bVisible)
  local SceneWidgetManagerModule = self:GetOtherSubModule("SceneWidgetManager")
  if SceneWidgetManagerModule then
    local HomesteadButlerNPCIconSystem = SceneWidgetManagerModule:GetSubModuleSystem("HomesteadButlerNPCIcon")
    if HomesteadButlerNPCIconSystem then
      HomesteadButlerNPCIconSystem:SetAllControllersVisibleState(bVisible)
    end
  end
end

return s_CSM_H_HomesteadGuest
