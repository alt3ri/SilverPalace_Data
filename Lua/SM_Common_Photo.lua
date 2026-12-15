local SM_Common_Photo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Photo.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Photo/SMC_Common_Photo"):New()
SM_Common_Photo.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Photo/SL_Common_Photo"):New()

function SM_Common_Photo:OnInitialize(MainModuleConfig)
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.PhotoUI, self, self.OnCheckPhotoUIJumpParam)
end

function SM_Common_Photo:OnUnInitialize()
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.PhotoUI)
end

function SM_Common_Photo:OnCheckPhotoUIJumpParam()
  local CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if CharacterInfoFacade and CharacterInfoFacade:IsHeroDuringUltimateSkillPlayingSequence() then
    _SP.Logger.Log("SM_Common_Photo:OnCheckPhotoUIJumpParam skipped, hero is during ultimate skill sequence")
    return false
  end
  local Elevator = self:GetOtherSubModule("Elevator")
  if Elevator and Elevator:CheckPlayerInElevator() then
    self:ShowToastByID(1000012211)
    _SP.Logger.Log("SM_Common_Photo:OnCheckPhotoUIJumpParam skipped, character is in elevator")
    return false
  end
  local PublicTransit = self:GetOtherSubModule("PublicTransit")
  if PublicTransit and PublicTransit:CheckPlayerInTransit() then
    self:ShowToastByID(1000012211)
    _SP.Logger.Log("SM_Common_Photo:OnCheckPhotoUIJumpParam skipped, character is in public transit")
    return false
  end
  return true
end

function SM_Common_Photo:StartTakingPhoto()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:OnPhotoStarted()
  end
end

function SM_Common_Photo:FinishTakingPhoto()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:OnPhotoFinished()
  end
end

function SM_Common_Photo:GetIsPhotoStart()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    return PhotoSystem:GetIsPhotoStart()
  end
end

function SM_Common_Photo:StartNormalPhoto(Source)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:BackToHUDBackgroud()
    PhotoSystem:SetOpenSource(Source)
  end
  _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_Photo", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, nil, {})
end

function SM_Common_Photo:StartTaskPhoto(DetectionGroupID)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if not PhotoSystem then
    return false
  end
  PhotoSystem:StartTaskPhoto(DetectionGroupID)
  PhotoSystem:SetOpenSource(self.SubModuleConfig.OpenPhotoSource.Interaction)
  PhotoSystem:CapturePhotoTaskSnapshot(DetectionGroupID)
  _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_Photo", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, nil, {})
  return true
end

function SM_Common_Photo:StartSequencePhoto()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:StartSequencePhoto()
    PhotoSystem:SetOpenSource(self.SubModuleConfig.OpenPhotoSource.Scenario)
  end
  _SP.SystemFunctionController:SwitchFloatingGroup("PhotoUIFloating", "RomanticDataSeqPhoto", {}, false)
end

function SM_Common_Photo:RegisterOnRequestPhotoDelegate(luaObject, callback, ...)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    return PhotoSystem:RegisterOnRequestPhotoDelegate(luaObject, callback, ...)
  end
end

function SM_Common_Photo:UnRegisterOnRequestPhotoDelegate(bindID)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:UnRegisterOnRequestPhotoDelegate(bindID)
  end
end

function SM_Common_Photo:RegisterOnSavePhotoDelegate(luaObject, callback, ...)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    return PhotoSystem:RegisterOnSavePhotoDelegate(luaObject, callback, ...)
  end
end

function SM_Common_Photo:UnRegisterOnSavePhotoDelegate(bindID)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:UnRegisterOnSavePhotoDelegate(bindID)
  end
end

function SM_Common_Photo:RegisterOnPhotoDetectionDelegate(luaObject, callback, ...)
  local DetectionSystem = self:GetSubModuleSystem("PhotoDetectionSystem")
  if DetectionSystem then
    return DetectionSystem:RegisterOnPhotoDetectionDelegate(luaObject, callback, ...)
  end
end

function SM_Common_Photo:UnRegisterOnPhotoDetectionDelegate(bindID)
  local DetectionSystem = self:GetSubModuleSystem("PhotoDetectionSystem")
  if DetectionSystem then
    DetectionSystem:UnRegisterOnPhotoDetectionDelegate(bindID)
  end
end

function SM_Common_Photo:RegisterOnSelectPhotoCharacterChanged(luaObject, callback, ...)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:RegisterOnSelectPhotoCharacterChanged(luaObject, callback, ...)
  end
end

function SM_Common_Photo:UnRegisterOnSelectPhotoCharacterChanged(bindID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:UnRegisterOnSelectPhotoCharacterChanged(bindID)
  end
end

function SM_Common_Photo:RegisterOnRequestCharacterFinished(luaObject, callback, ...)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:RegisterOnRequestCharacterFinished(luaObject, callback, ...)
  end
end

function SM_Common_Photo:UnRegisterOnRequestCharacterFinished(bindID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:UnRegisterOnRequestCharacterFinished(bindID)
  end
end

function SM_Common_Photo:SetSelectPhotoCharacter(characterID, bFromController)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:SetSelectPhotoCharacter(characterID, true == bFromController)
  end
end

function SM_Common_Photo:IsControllerMoveArmed()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:IsControllerMoveArmed()
  end
  return false
end

function SM_Common_Photo:SetControllerMoveArmed(bArmed)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:SetControllerMoveArmed(bArmed)
  end
end

function SM_Common_Photo:UpdateControllerMoveCharacter(axis, bStartMove)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:UpdateControllerMoveCharacter(axis, bStartMove)
  end
  return false
end

function SM_Common_Photo:EndControllerMoveCharacter()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:EndControllerMoveCharacter()
  end
  return false
end

function SM_Common_Photo:ExitControllerMoveMode()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:ExitControllerMoveMode()
  end
end

function SM_Common_Photo:GetSelectPhotoCharacter()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetSelectPhotoCharacter()
  end
end

function SM_Common_Photo:GetSelectPhotoCharacterHandleID()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetSelectPhotoCharacterHandleID()
  end
end

function SM_Common_Photo:GetSelectPhotoCharacterScreenRect()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetSelectPhotoCharacterScreenRect()
  end
  return false, 0, 0, 0, 0
end

function SM_Common_Photo:GetDetectionTipPoints()
  local DetectionSystem = self:GetSubModuleSystem("PhotoDetectionSystem")
  if DetectionSystem then
    return DetectionSystem:GetDetectionTipPoints()
  end
end

function SM_Common_Photo:RegisterOnPhotoTaskFinishedDelegate(luaObject, callback, ...)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    return PhotoSystem:RegisterOnPhotoTaskFinishedDelegate(luaObject, callback, ...)
  end
end

function SM_Common_Photo:UnRegisterOnPhotoTaskFinishedDelegate(bindID)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:UnRegisterOnPhotoTaskFinishedDelegate(bindID)
  end
end

function SM_Common_Photo:GetDetectionDescription()
  local DetectionSystem = self:GetSubModuleSystem("PhotoDetectionSystem")
  if DetectionSystem then
    return DetectionSystem:GetDetectionDescription()
  end
end

function SM_Common_Photo:GetDetectionTargetList()
  local DetectionSystem = self:GetSubModuleSystem("PhotoDetectionSystem")
  if DetectionSystem then
    return DetectionSystem:GetDetectionTargetList()
  end
end

function SM_Common_Photo:SetDetectionRange(leftTop, rightBottom)
  local DetectionSystem = self:GetSubModuleSystem("PhotoDetectionSystem")
  if DetectionSystem then
    DetectionSystem:SetDetectionRange(leftTop, rightBottom)
  end
end

function SM_Common_Photo:OnTakePhoto()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:TakePhoto()
  end
end

function SM_Common_Photo:RenderPhoto(widget)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:RenderPhoto(widget)
  end
end

function SM_Common_Photo:OnSavePhoto()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:SavePhoto()
  end
end

function SM_Common_Photo:GetPhotoMode()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    return PhotoSystem:GetPhotoMode()
  end
end

function SM_Common_Photo:HideModel(Type, bHide)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:HideModel(Type, bHide)
  end
end

function SM_Common_Photo:OnCameraZoomed(ZoomValue)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:OnCameraZoomed(ZoomValue)
  end
end

function SM_Common_Photo:OnCameraRotated(InputVector2D)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:OnCameraRotated(InputVector2D)
  end
end

function SM_Common_Photo:OnCameraMoved(InputVector2D)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:OnCameraMoved(InputVector2D)
  end
end

function SM_Common_Photo:GetDefaultZoomRatio()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    return PhotoSystem:GetDefaultZoomRatio()
  end
end

function SM_Common_Photo:GetPhotoZoom()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    return PhotoSystem:GetPhotoZoom()
  end
end

function SM_Common_Photo:SetPhotoZoom(ZoomRatio)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:SetPhotoZoom(ZoomRatio)
  end
end

function SM_Common_Photo:GetPhotoSaveDirectory()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  return nil ~= PhotoSystem and PhotoSystem:GetPhotoSaveDirectory() or nil
end

function SM_Common_Photo:GetPhotoSavedFilePath()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  return nil ~= PhotoSystem and PhotoSystem:GetPhotoSavedFilePath() or nil
end

function SM_Common_Photo:GetPhotoMainCharacterID()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  return nil ~= PhotoSystem and PhotoSystem:GetPhotoMainCharacterID()
end

function SM_Common_Photo:GetPhotoTabList()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  return nil ~= PhotoSystem and PhotoSystem:GetPhotoTabList()
end

function SM_Common_Photo:ResetAllSetting()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:ResetCameraInfo()
  end
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:ResetCameraInfo()
  end
end

function SM_Common_Photo:GetCameraSettingList()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetCameraSettingList()
  end
end

function SM_Common_Photo:SetPhotoSettingValue(settingID, value)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:SetPhotoSettingValue(settingID, value)
  end
end

function SM_Common_Photo:GetPhotoSettingValue(settingID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetPhotoSettingValue(settingID)
  end
end

function SM_Common_Photo:ResetPhotoSettingValue(settingID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:ResetPhotoSettingValue(settingID)
  end
end

function SM_Common_Photo:SetWorldTimeAndWeather(worldTime, weather)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:SetWorldTimeAndWeather(worldTime, weather)
  end
end

function SM_Common_Photo:GetCharacterList()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetCharacterList()
  end
end

function SM_Common_Photo:GetCharacterAnimationList(characterID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetCharacterAnimationList(characterID)
  end
end

function SM_Common_Photo:GetCharacterEmojiList(characterID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetCharacterEmojiList(characterID)
  end
end

function SM_Common_Photo:GetCharacterControlConfig(ID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetCharacterControlConfig(ID)
  end
end

function SM_Common_Photo:GetGroupPhotoCharacterInfo(characterID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetGroupPhotoCharacterInfo(characterID)
  end
end

function SM_Common_Photo:IsAddGroupPhotoCharacter(characterID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:IsAddGroupPhotoCharacter(characterID)
  end
end

function SM_Common_Photo:AddGroupPhotoCharacter(characterID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:AddGroupPhotoCharacter(characterID)
  end
end

function SM_Common_Photo:RemoveGroupPhotoCharacter(characterID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:RemoveGroupPhotoCharacter(characterID)
  end
end

function SM_Common_Photo:TryBeginDragCharacter(absPos)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:TryBeginDragCharacter(absPos)
  end
end

function SM_Common_Photo:UpdateDragCharacter(absPos)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:UpdateDragCharacter(absPos)
  end
end

function SM_Common_Photo:EndDragCharacter()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:EndDragCharacter()
  end
end

function SM_Common_Photo:CancelDragCharacter()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:CancelDragCharacter()
  end
end

function SM_Common_Photo:RotateCharacter(characterID, newRotation)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:RotateCharacter(characterID, newRotation)
  end
end

function SM_Common_Photo:PlayCharacterAnimation(characterID, animationID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:PlayCharacterAnimation(characterID, animationID)
  end
end

function SM_Common_Photo:PauseCharacterAnimation(characterID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:PauseCharacterAnimation(characterID)
  end
end

function SM_Common_Photo:StopCharacterAnimation(characterID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:StopCharacterAnimation(characterID)
  end
end

function SM_Common_Photo:PlayCharacterEmoji(characterID, emojiID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:PlayCharacterEmoji(characterID, emojiID)
  end
end

function SM_Common_Photo:StopCharacterEmoji(characterID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:StopCharacterEmoji(characterID)
  end
end

function SM_Common_Photo:GetSettingGroupById(groupId)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetSettingGroupById(groupId)
  end
end

function SM_Common_Photo:GetSettingConfigById(settingid)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetSettingConfigById(settingid)
  end
end

function SM_Common_Photo:IsShowCameraSetting(settingid)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:IsShowCameraSetting(settingid)
  end
end

function SM_Common_Photo:RegisterOnPhotoSettingChanged(luaObject, callback, ...)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:RegisterOnPhotoSettingChanged(luaObject, callback, ...)
  end
end

function SM_Common_Photo:UnRegisterOnPhotoSettingChanged(bindID)
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:UnRegisterOnPhotoSettingChanged(bindID)
  end
end

function SM_Common_Photo:ShowToastByID(ToastID, ...)
  if not ToastID or ToastID <= 0 then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:ShowToastWidgetByID(ToastID, nil, ...)
  end
end

function SM_Common_Photo:GetPhotoSource()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    return PhotoSystem.OpenSource
  end
end

function SM_Common_Photo:SetOpenSource(Source)
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    PhotoSystem:SetOpenSource(Source)
  end
end

function SM_Common_Photo:GetPhotoTaskTrackInfo()
  local PhotoSystem = self:GetSubModuleSystem("PhotoSystem")
  if PhotoSystem then
    return PhotoSystem:GetPhotoTaskSnapshot()
  end
end

function SM_Common_Photo:GetGroupPhotoCharacterTrackInfo()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetGroupPhotoCharacterTrackInfo()
  end
  return {}
end

function SM_Common_Photo:GetWorldTimeWeatherTrackInfo()
  local PhotoSettingSystem = self:GetSubModuleSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    return PhotoSettingSystem:GetWorldTimeWeatherTrackInfo()
  end
end

return SM_Common_Photo
