local SM_Common_RoleManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_RoleManager.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RoleManager/SMC_Common_RoleManager"):New()
SM_Common_RoleManager.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RoleManager/SL_Common_RoleManager"):New()
local RMFunctionDispatcher = {}

function RMFunctionDispatcher:new()
  local instance = setmetatable({
    prioritySystemList = {}
  }, RMFunctionDispatcher)
  return instance
end

function RMFunctionDispatcher:__index(key)
  for _, system in ipairs(self.prioritySystemList) do
    if nil ~= system[key] then
      local function cachedFunc(_, ...)
        return system[key](system, ...)
      end
      
      rawset(self, key, cachedFunc)
      return cachedFunc
    end
  end
  return RMFunctionDispatcher[key]
end

function RMFunctionDispatcher:AppendSubSystem(subSystem)
  table.insert(self.prioritySystemList, subSystem)
end

function SM_Common_RoleManager:OnConstruct(MainModuleConfig)
  self.FunctionDispatcher = RMFunctionDispatcher:new()
  self.RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  local coreSystemName = self.SubModuleConfig.SubSystemDispatcher[MainModuleConfig.ModuleType]
  if coreSystemName and "CharacterOperatorSystem" ~= coreSystemName then
    local coreSystem = self:GetSubModuleSystem(coreSystemName)
    if coreSystem then
      self.FunctionDispatcher:AppendSubSystem(coreSystem)
    end
  end
  self.FunctionDispatcher:AppendSubSystem(self:GetSubModuleSystem("CharacterOperatorSystem"))
end

function SM_Common_RoleManager:OnInitialize(MainModuleConfig)
end

function SM_Common_RoleManager:OnUnInitialize()
  self.RoleManagerSystem = nil
end

function SM_Common_RoleManager:NeedAutoTickSystem()
  return true
end

function SM_Common_RoleManager:CreateCharacterList(tCreateCharacterInfo, InElementAttributeInfo)
  self.FunctionDispatcher:CreateCharacterList(tCreateCharacterInfo, InElementAttributeInfo)
end

function SM_Common_RoleManager:InitSingleCharacterAttribute(tAttributeInitInfo)
  self.FunctionDispatcher:InitSingleCharacterAttribute(tAttributeInitInfo)
end

function SM_Common_RoleManager:UpdateCharacterAttribute(tCharacterAttributeInfo)
  self.FunctionDispatcher:UpdateCharacterAttribute(tCharacterAttributeInfo)
end

function SM_Common_RoleManager:UpdateCharacterAttributes(inst_id, attribute_data_map, attribute_source)
  self.FunctionDispatcher:UpdateCharacterAttributes(inst_id, attribute_data_map, attribute_source)
end

function SM_Common_RoleManager:SetCharacterTransform(In_Transform)
  self.FunctionDispatcher:SetCharacterTransform(In_Transform)
end

function SM_Common_RoleManager:RequestObserveGameEffectPreload(gameEffectID)
  self.FunctionDispatcher:RequestObserveGameEffectPreload(gameEffectID)
end

function SM_Common_RoleManager:GetCurrentCharacterSlot()
  local CharacterInstanceIndex = self.SubSystems.CharacterOperatorSystem:GetCurRoleIndex()
  local TeamData = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule"):GetSubModuleSystem("TeamData")
  return TeamData:GetCurrentCharacterIndexToSlot(CharacterInstanceIndex)
end

function SM_Common_RoleManager:GetCharacterTransform()
  return self.FunctionDispatcher:GetCharacterTransform()
end

function SM_Common_RoleManager:UpdateElementInfo()
  self.FunctionDispatcher:UpdateElementInfo()
end

function SM_Common_RoleManager:GetAffixIDsFromElementState(inst_id)
  return self.FunctionDispatcher:GetAffixIDsFromElementState(inst_id)
end

function SM_Common_RoleManager:GetCurrentCharacterInstIDMap()
  return self.FunctionDispatcher:GetCurrentCharacterInstIDMap()
end

function SM_Common_RoleManager:PlayCommonGameEffect(InGEID)
  return self.FunctionDispatcher:PlayCommonGameEffect(InGEID)
end

function SM_Common_RoleManager:PlayGameEffect(Handle)
  if self.RoleManagerSystem == nil then
    _SP.Logger.LogWarn("SM_Common_RoleManager:PlayGameEffect RoleManagerSystem is nil")
    return false
  end
  return self.RoleManagerSystem:PlayRegisteredGameEffect(Handle)
end

function SM_Common_RoleManager:GetGameEffectDuration(Handle)
  if self.RoleManagerSystem == nil then
    _SP.Logger.LogWarn("SM_Common_RoleManager:GetGameEffectDuration RoleManagerSystem is nil")
    return 0
  end
  return self.RoleManagerSystem:GetGameEffectDurationByHandle(Handle)
end

function SM_Common_RoleManager:StopGameEffect(Handle)
  if self.RoleManagerSystem == nil then
    _SP.Logger.LogWarn("SM_Common_RoleManager:StopGameEffect RoleManagerSystem is nil")
    return
  end
  self.RoleManagerSystem:StopGameEffect(Handle)
end

function SM_Common_RoleManager:StartExpose()
  return self.FunctionDispatcher:StartExpose()
end

function SM_Common_RoleManager:ExitExpose()
  return self.FunctionDispatcher:ExitExpose()
end

function SM_Common_RoleManager:IsGettingUpFromSavePoint()
  return self.FunctionDispatcher:IsGettingUpFromSavePoint()
end

function SM_Common_RoleManager:PlayerGetUpFromSavePoint(GEID)
  return self.FunctionDispatcher:PlayerGetUpFromSavePoint(GEID)
end

function SM_Common_RoleManager:RequestAutoStandUp(SpawnTransform)
  return self.FunctionDispatcher:RequestAutoStandUp(SpawnTransform)
end

function SM_Common_RoleManager:TryExitSitChair()
  return self.FunctionDispatcher:TryExitSitChair()
end

function SM_Common_RoleManager:TryPlayerAssassinate(AttackerAnchor)
  return self.FunctionDispatcher:TryPlayerAssassinate(AttackerAnchor)
end

function SM_Common_RoleManager:TryPlayerEnterSneak()
  return self.FunctionDispatcher:TryPlayerEnterSneak()
end

function SM_Common_RoleManager:TryPlayerExitSneak()
  return self.FunctionDispatcher:TryPlayerExitSneak()
end

function SM_Common_RoleManager:TrySwitchToProtagonist()
  return self.FunctionDispatcher:TrySwitchToProtagonist()
end

function SM_Common_RoleManager:TrySwitchToProtagonistWithGE(bPlaySwitchGE)
  if self.RoleManagerSystem == nil then
    _SP.Logger.LogWarn("SM_Common_RoleManager:TrySwitchToProtagonistWithGE RoleManagerSystem is nil")
    return false
  end
  return self.RoleManagerSystem:TrySwitchToProtagonist(bPlaySwitchGE)
end

function SM_Common_RoleManager:TrySwitchOutProtagonist()
  return self.FunctionDispatcher:TrySwitchOutProtagonist()
end

function SM_Common_RoleManager:RequestExtraPSMLoad(PSMName)
  return self.FunctionDispatcher:RequestExtraPSMLoad(PSMName)
end

function SM_Common_RoleManager:RequestExtraPSMUnLoad(PSMName)
  return self.FunctionDispatcher:RequestExtraPSMUnLoad(PSMName)
end

function SM_Common_RoleManager:WasExtraPSMLoadCompleted(PSMName)
  return self.FunctionDispatcher:WasExtraPSMLoadCompleted(PSMName)
end

function SM_Common_RoleManager:GetActivatedExtraPSMName()
  return self.FunctionDispatcher:GetActivatedExtraPSMName()
end

function SM_Common_RoleManager:RequestExtraPSMLoadForCharacter(CharacterID, PSMName)
  return self.FunctionDispatcher:RequestExtraPSMLoadForCharacter(CharacterID, PSMName)
end

function SM_Common_RoleManager:RequestExtraPSMUnLoadForCharacter(CharacterID, PSMName)
  return self.FunctionDispatcher:RequestExtraPSMUnLoadForCharacter(CharacterID, PSMName)
end

function SM_Common_RoleManager:GetRoleOuterState()
  return self.FunctionDispatcher:GetRoleOuterState()
end

function SM_Common_RoleManager:IsRoleManagerReady()
  return self.FunctionDispatcher:IsRoleManagerReady()
end

function SM_Common_RoleManager:IsRoleManagerFsmActivate()
  return self.FunctionDispatcher:IsRoleManagerFsmActivate()
end

function SM_Common_RoleManager:TryTeamDie(InIsTeamDie)
  return self.FunctionDispatcher:TryTeamDie(InIsTeamDie)
end

function SM_Common_RoleManager:EnterInteract()
  return self.FunctionDispatcher:EnterInteract()
end

function SM_Common_RoleManager:ExitInteract()
  return self.FunctionDispatcher:ExitInteract()
end

function SM_Common_RoleManager:PlayHealEffect()
  self.FunctionDispatcher:PlayHealEffect()
end

function SM_Common_RoleManager:TeleportCurrentCharacter(TargetTransform, bIsFeetBase, CameraResetMode)
  self.FunctionDispatcher:TeleportCurrentCharacter(TargetTransform, bIsFeetBase, CameraResetMode)
end

function SM_Common_RoleManager:DisableAllInputAction(bDisable)
  self.FunctionDispatcher:DisableAllInputAction(bDisable)
end

function SM_Common_RoleManager:DisableAllInputActionExceptMove(bDisable)
  self.FunctionDispatcher:DisableAllInputActionExceptMove(bDisable)
end

function SM_Common_RoleManager:HideCurrentCharacter()
  self.FunctionDispatcher:ShowHideCurrentCharacter(false)
end

function SM_Common_RoleManager:ShowCurrentCharacter()
  self.FunctionDispatcher:ShowHideCurrentCharacter(true)
end

function SM_Common_RoleManager:ShowFirstMonster()
  self.FunctionDispatcher:ShowHideFirstMonster(true)
end

function SM_Common_RoleManager:HideFirstMonster()
  self.FunctionDispatcher:ShowHideFirstMonster(false)
end

function SM_Common_RoleManager:IsRidingState()
  if not self.SubSystems.VehicleManager then
    return false
  end
  return self.SubSystems.VehicleManager:IsRidingState()
end

function SM_Common_RoleManager:GetRidingStateDetail()
  if not self.SubSystems.VehicleManager then
    return false, false, false
  end
  return self.SubSystems.VehicleManager:GetRidingStateDetail()
end

function SM_Common_RoleManager:CanVehicleEnterFlyingMode()
  if not self.SubSystems.VehicleManager then
    return false
  end
  return self.SubSystems.VehicleManager:CanVehicleEnterFlyingMode()
end

function SM_Common_RoleManager:IsTransitingRidingState()
  if not self.SubSystems.VehicleManager then
    return false
  end
  return self.SubSystems.VehicleManager:IsTransitingRidingState()
end

function SM_Common_RoleManager:IsVehicleInFloatState()
  if not self.SubSystems.VehicleManager then
    return false
  end
  return self.SubSystems.VehicleManager:IsVehicleInFloatState()
end

function SM_Common_RoleManager:TryExitVehicle()
  if not self.SubSystems.VehicleManager then
    return
  end
  return self.SubSystems.VehicleManager:TryExitVehicle()
end

function SM_Common_RoleManager:GetOffVehicle()
  if not self.SubSystems.VehicleManager then
    return
  end
  return self.SubSystems.VehicleManager:GetOffVehicle()
end

function SM_Common_RoleManager:CanInteractVehicle()
  if not self.SubSystems.VehicleManager then
    return false, false, false
  end
  return self.SubSystems.VehicleManager:CanInteractVehicle()
end

function SM_Common_RoleManager:SetForbidInteractVehicle(bForbid)
  if not self.SubSystems.VehicleManager then
    return
  end
  self.SubSystems.VehicleManager:SetForbidInteractVehicle(bForbid)
end

function SM_Common_RoleManager:GetVehicleAttrValue(attr_name)
  if not self.SubSystems.VehicleManager then
    return 0
  end
  return self.SubSystems.VehicleManager:GetVehicleAttrValue(attr_name)
end

function SM_Common_RoleManager:ApplyVehicleBuff(buff_id)
  if not self.SubSystems.VehicleManager then
    return false
  end
  return self.SubSystems.VehicleManager:ApplyVehicleBuff(buff_id)
end

function SM_Common_RoleManager:CancelVehicleBuff(buff_id)
  if not self.SubSystems.VehicleManager then
    return false
  end
  return self.SubSystems.VehicleManager:CancelVehicleBuff(buff_id)
end

function SM_Common_RoleManager:ClearVehicleBuffs()
  if not self.SubSystems.VehicleManager then
    return
  end
  return self.SubSystems.VehicleManager:ClearVehicleBuffs()
end

function SM_Common_RoleManager:IsCharacterInNormalLocomotion()
  return self.FunctionDispatcher:IsCharacterInNormalLocomotion()
end

function SM_Common_RoleManager:SetCharacterInFightOverrideFlag(isInFight, bShouldChangeWeaponAppearance, bPlayEquipOnPSEffect, bPlayLastWeaponUnEquipPSEffect, bOverridePawnMat)
  self.FunctionDispatcher:SetCharacterInFightOverrideFlag(isInFight, bShouldChangeWeaponAppearance, bPlayEquipOnPSEffect, bPlayLastWeaponUnEquipPSEffect, bOverridePawnMat)
end

function SM_Common_RoleManager:ResetCharacterInFightOverrideFlag()
  self.FunctionDispatcher:ResetCharacterInFightOverrideFlag()
end

function SM_Common_RoleManager:RequestCapture(InCaptureTargetID, InEnterDuration, InAppearDuration)
  self.FunctionDispatcher:RequestCapture(InCaptureTargetID, InEnterDuration, InAppearDuration)
end

function SM_Common_RoleManager:RequestCaptureFocus(InCaptureTargetID, InEnterDuration, InAppearDuration, InFocusPoint)
  self.FunctionDispatcher:RequestCaptureFocus(InCaptureTargetID, InEnterDuration, InAppearDuration, InFocusPoint)
end

function SM_Common_RoleManager:ExitCaptureFocus()
  self.FunctionDispatcher:ExitCaptureFocus()
end

function SM_Common_RoleManager:RequestFocus()
  return self.FunctionDispatcher:RequestFocus()
end

function SM_Common_RoleManager:ExitFocus()
  self.FunctionDispatcher:ExitFocus()
end

function SM_Common_RoleManager:ExitActionState(bIsThrowOut)
  self.FunctionDispatcher:ExitActionState(bIsThrowOut)
end

function SM_Common_RoleManager:RequestAbsorb(EnterDuration, AppearDuration)
  return self.FunctionDispatcher:RequestAbsorb(EnterDuration, AppearDuration)
end

function SM_Common_RoleManager:RequestLantern(In_Name, FXEnterDuration, FXAppearDuration, MeshEnterDuration)
  return self.FunctionDispatcher:RequestLantern(In_Name, FXEnterDuration, FXAppearDuration, MeshEnterDuration)
end

function SM_Common_RoleManager:ExitLantern(In_Name, bLanternForceExit, FXExitDuration, FXDissolveTime, MeshExitDuration)
  self.FunctionDispatcher:ExitLantern(In_Name, bLanternForceExit, FXExitDuration, FXDissolveTime, MeshExitDuration)
end

function SM_Common_RoleManager:PlayNPCBeExposedGameEffect(gameEffectID, NPCInstanceID)
  return self.FunctionDispatcher:PlayNPCBeExposedGameEffect(gameEffectID, NPCInstanceID)
end

function SM_Common_RoleManager:StopNPCBeExposedGameEffect()
  return self.FunctionDispatcher:StopNPCBeExposedGameEffect()
end

function SM_Common_RoleManager:SetCurrentCharacterToBattleState(bShouldChangeWeaponAppearance)
  self.FunctionDispatcher:SetCurrentCharacterToBattleState(bShouldChangeWeaponAppearance)
end

function SM_Common_RoleManager:GetCameraLocationRotation()
  return self.FunctionDispatcher:GetCameraLocationRotation()
end

function SM_Common_RoleManager:GetCharacterLocation()
  return self.FunctionDispatcher:GetCharacterLocation()
end

function SM_Common_RoleManager:GetCharacterRotation()
  return self.FunctionDispatcher:GetCharacterRotation()
end

function SM_Common_RoleManager:GetCharacterDirection()
  return self.FunctionDispatcher:GetCharacterDirection()
end

function SM_Common_RoleManager:GetCurrentCharacterLocation()
  return self.FunctionDispatcher:GetCurrentCharacterLocation()
end

function SM_Common_RoleManager:GetCurrentCharacterFeetLocation()
  return self.FunctionDispatcher:GetCurrentCharacterFeetLocation()
end

function SM_Common_RoleManager:GetCurrentCharacterInstID()
  return self.FunctionDispatcher:GetCurRoleID()
end

function SM_Common_RoleManager:GetCurrentCharacterID()
  return self.FunctionDispatcher:GetCurrentCharacterID()
end

function SM_Common_RoleManager:GetSocketLocationAndOffset()
  return self.FunctionDispatcher:GetSocketLocationAndOffset()
end

function SM_Common_RoleManager:NotifyStartAssembleCharactersFromLua(teleportTransform, desiredSlotIndex, bSilenceSwitch)
  return self.SubSystems.CharacterOperatorSystem:NotifyStartAssembleCharactersFromLua(teleportTransform, desiredSlotIndex, bSilenceSwitch)
end

function SM_Common_RoleManager:ForceStartAssembleCharactersFromLua(teleportTransform, desiredSlotIndex, bSilenceSwitch)
  return self.SubSystems.CharacterOperatorSystem:ForceStartAssembleCharactersFromLua(teleportTransform, desiredSlotIndex, bSilenceSwitch)
end

function SM_Common_RoleManager:CallRegisteredPlayerBuffEffectList(buff_effect_id_list)
  return self.SubSystems.CharacterOperatorSystem:CallRegisteredPlayerBuffEffectList(buff_effect_id_list)
end

function SM_Common_RoleManager:CallUnRegisteredPlayerBuffEffectList(buff_effect_id_list)
  return self.SubSystems.CharacterOperatorSystem:CallUnRegisteredPlayerBuffEffectList(buff_effect_id_list)
end

function SM_Common_RoleManager:GetFunctionState(InState)
  return self.SubSystems.CharacterOperatorSystem:GetFunctionState(InState)
end

function SM_Common_RoleManager:PreloadGameEffects(gameEffectIDList)
  return self.SubSystems.CharacterOperatorSystem:PreloadGameEffects(gameEffectIDList)
end

function SM_Common_RoleManager:IsGameEffectReady(EffectID)
  return self.RoleManagerSystem ~= nil and self.RoleManagerSystem:IsGameEffectPreloadComplete(EffectID)
end

function SM_Common_RoleManager:UnloadGameEffects(GEHandles)
  self.SubSystems.CharacterOperatorSystem:UnloadGameEffects(GEHandles)
end

function SM_Common_RoleManager:ActiveExtraPosture(PSM_Name, bDirectly)
  local ExtraPostureManager = self.SubSystems.ExtraPostureManager
  if bDirectly then
    ExtraPostureManager:ActiveExtraPosture(PSM_Name)
  else
    ExtraPostureManager:ActiveExtraPostureByDispatcher(PSM_Name)
  end
end

function SM_Common_RoleManager:DeActiveExtraPosture(PSM_Name, bDirectly)
  local ExtraPostureManager = self.SubSystems.ExtraPostureManager
  if bDirectly then
    ExtraPostureManager:DeActiveExtraPosture(PSM_Name)
  else
    ExtraPostureManager:DeActiveExtraPostureByDispatcher(PSM_Name)
  end
end

function SM_Common_RoleManager:SetSimulateMove(Direction, Duration)
  self.SubSystems.RoleManager_SimulateOperator:SetSimulateMove(Direction, Duration)
end

function SM_Common_RoleManager:StopSimulateMove()
  self.SubSystems.RoleManager_SimulateOperator:StopSimulateMove()
end

function SM_Common_RoleManager:TestGemData(FSP_OutsideBattleData)
  self.SubSystems.CharacterOperatorSystem:TestGemData(FSP_OutsideBattleData)
end

function SM_Common_RoleManager:GetLockData()
  return self.SubSystems.CharacterLockSystem:GetLockData()
end

function SM_Common_RoleManager:DisableCharacterSpecialAction(bDisable)
  if self.FunctionDispatcher ~= nil then
    self.FunctionDispatcher:DisableCharacterSpecialAction(bDisable)
  end
end

function SM_Common_RoleManager:SetCharacterAssembleSkinID(PawnID, SkinID)
  self.SubSystems.CharacterOperatorSystem:SetCharacterAssembleSkinID(PawnID, SkinID)
end

function SM_Common_RoleManager:ApplyCharacterSkin(PawnID, SkinIdx)
  local ret = false
  if self.FunctionDispatcher ~= nil then
    ret = self.FunctionDispatcher:ApplyCharacterSkin(PawnID, SkinIdx)
  end
  return ret
end

function SM_Common_RoleManager:GetCharacterDefaultSkin(PawnID)
  local skinIdx = -1
  if self.FunctionDispatcher ~= nil then
    skinIdx = self.FunctionDispatcher:GetCharacterDefaultSkin(PawnID)
  end
  return skinIdx
end

function SM_Common_RoleManager:ApplyCharacterSkinWithHandle(PawnID, SkinID)
  self.SubSystems.CharacterOperatorSystem:ApplyCharacterSkinWithHandle(PawnID, SkinID)
end

function SM_Common_RoleManager:ResetCharacterSkin(PawnID)
  local ret = false
  if self.FunctionDispatcher ~= nil then
    ret = self.FunctionDispatcher:ResetCharacterSkin(PawnID)
  end
  return ret
end

function SM_Common_RoleManager:ResetToDefaultSkinWithHandle(PawnID)
  self.SubSystems.CharacterOperatorSystem:ResetToDefaultSkinWithHandle(PawnID)
end

function SM_Common_RoleManager:SetActiveSkinIndex(PawnID, SkinIdx)
  if self.FunctionDispatcher ~= nil then
    self.FunctionDispatcher:SetActiveSkinIndex(PawnID, SkinIdx)
  end
end

function SM_Common_RoleManager:RefreshEnterExitBattleEffect()
  if self.FunctionDispatcher ~= nil then
    self.FunctionDispatcher:RefreshEnterExitBattleEffect()
  end
end

return SM_Common_RoleManager
