local s_CSM_CAI_TaskCameraActionInstanceManagerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CameraActionState = {
  None = 0,
  BlackFadeIn = 1,
  BlendIn = 2,
  Playing = 3,
  BlendOut = 4,
  BlackFadeOut = 5,
  Deactivate = 6
}
local LookAtType = {
  Disable = 1,
  LookAt = 2,
  FollowCamera = 3
}

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:OnConstruct()
  self.TableConfigID = -1
  self.NextTableConfigID = -1
  self.VisitedTableConfigIDSet = {}
  self.OrbCameraLoadId = nil
  self.CameraSystemActiveId = nil
  self.CurrentCameraActionState = CameraActionState.None
  self.CurrentCameraActionStateIndex = 1
  self.CameraActionStateInfoList = {}
  self.bNeedUpdateCameraAction = false
  self.bDisableOpenUIKey = false
  self.CommonOrbCameraCurveLoadedDelegateId = nil
  self.AdditiveCameraName = ""
  self.AdditiveCameraID = nil
  self.TableConfigID = -1
  self.TimerEvent_CameraDuration = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_CameraDuration:Bind(self, self.LastCameraActionStateEnd)
  self.TimerEvent_UIBlackFade = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_UIBlackFade:Bind(self, self.UIBlackFadeTimerEnd)
  self.UIBlackFadeBlendTime = 0.1
  self.UIBlackFadeInTime = 0
  self.UIBlackFadeOutTime = 0
  self.bNeedUIBlackFadeOut = false
  self.ResetCameraRotationSaveList = {}
  self.bNeedTick = false
  self.DisabledSystemFunctionTypeConfigMap = {
    [_SP.DataManager.DataEnumTypeConfig.ECameraActionDisableType.Default] = {
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MoveCharacter,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Jump,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Focus,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Ride,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Capture
    },
    [_SP.DataManager.DataEnumTypeConfig.ECameraActionDisableType.CanWalk] = {
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Jump,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Focus,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Ride,
      _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Capture
    }
  }
  self.DisabledSystemFunctionTypeMap = {}
  self.bLookAtDisabled = false
  self.bCanWalkEnable = false
  self.bUIInputDisable = false
  self.bWaitForDismount = false
  self.LookAtRequestTag = "TaskCameraActionInstanceManagerSystem"
  self.SystemFunctionControlllerReason = "TaskCameraActionInstanceManagerSystem"
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:OnInitialize()
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:OnUnInitialize()
  self:_UpdateUIInputDisable(false)
  self:UnregisterVehicleStateChangedSystemStateObserver()
  self:EndCameraAction()
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:RegisterVehicleStateChangedSystemStateObserver()
  local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if SystemStateObserver and not self.VehicleStateChangedSystemStateObserverId then
    self.VehicleStateChangedSystemStateObserverId = SystemStateObserver:RegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleInteractState, self, self.OnVehicleInteractStateChanged)
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UnregisterVehicleStateChangedSystemStateObserver()
  local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if SystemStateObserver and self.VehicleStateChangedSystemStateObserverId then
    SystemStateObserver:UnRegisterStateChanged(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleInteractState, self.VehicleStateChangedSystemStateObserverId)
    self.VehicleStateChangedSystemStateObserverId = nil
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:OnVehicleInteractStateChanged(InteractState, Source)
  if InteractState == UE.EVehicleInteractStatus.DismountSucceeded then
    self:ConsumeWaitForDismount()
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:ConsumeWaitForDismount()
  if self.bWaitForDismount then
    self.bWaitForDismount = false
    self:UnregisterVehicleStateChangedSystemStateObserver()
    self:UpdateCameraActionState()
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:NeedTick()
  return self.bNeedTick
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:StartCameraActionInstance(TableConfigID)
  self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:StartCameraActionInstance TableConfigID : %d", TableConfigID)
  self:StopCameraActionInstance()
  self:SaveActionStartOriginalCameraViewRotation()
  self:UpdateCameraActionFromTableConfig(TableConfigID)
  self.ParentSubModule:OnCameraActionStart(TableConfigID)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:StopCameraActionInstance()
  if self.TimerEvent_CameraDuration then
    self.TimerEvent_CameraDuration:Reset()
  end
  if self.TimerEvent_UIBlackFade then
    self.TimerEvent_UIBlackFade:Reset()
  end
  self:Call_BlackFadeOut(0)
  if self.CommonOrbCameraCurveLoadedDelegateId then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CommonOrbCameraCurveLoadedDelegateId)
    self.CommonOrbCameraCurveLoadedDelegateId = nil
  end
  self:TryDeactivateCamera()
  self:TryUnloadOrbCameraCurve()
  self:ResetCameraActionInstanceData()
  self:Call_LookAtFollowCameraMode(false)
  self:Call_DisableLookAt(false)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:OnCoreTick(DeltaTime)
  if not self.bNeedTick then
    return
  end
  if self.TimerEvent_CameraDuration then
    self.TimerEvent_CameraDuration:TickEvent(DeltaTime)
  end
  if self.TimerEvent_UIBlackFade then
    self.TimerEvent_UIBlackFade:TickEvent(DeltaTime)
  end
  if self.bWaitForDismount then
    local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
    if not RoleManagerSubModule or not RoleManagerSubModule:IsRidingState() then
      self:ConsumeWaitForDismount()
      return
    end
  end
  if self.bNeedUpdateCameraAction then
    self.bNeedUpdateCameraAction = false
    self:UpdateCameraActionState()
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:SaveActionStartOriginalCameraViewRotation()
  local CurrentPitch, CurrentYaw, CurrentRoll = _SP.CameraSystem:GetCameraViewRotation()
  self.ResetCameraRotationSaveList[#self.ResetCameraRotationSaveList + 1] = _SP.BaseType.FRotator:new(CurrentPitch, CurrentYaw, CurrentRoll)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:ResetCameraActionStateData()
  self.bNeedUpdateCameraAction = false
  self.UIBlackFadeInTime = 0
  self.UIBlackFadeOutTime = 0
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:ResetCameraActionInstanceData()
  self:ResetCameraActionStateData()
  self.CameraActionStateInfoList = {}
  self.VisitedTableConfigIDSet = {}
  self.CurrentCameraActionStateIndex = 1
  self.CurrentCameraActionState = CameraActionState.None
  self.bNeedTick = false
  self.ResetCameraRotationSaveList = {}
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionFromTableConfig(TableConfigID)
  local Table_CameraInstance = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskCameraActionInstance, TableConfigID)
  if not Table_CameraInstance then
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionFromTableConfig Table_CameraInstance is nil for TableConfigID : %d", TableConfigID)
    self:MarkActionEarlyReturned()
    return
  end
  self.TableConfigID = TableConfigID
  self.VisitedTableConfigIDSet[self.TableConfigID] = true
  self.bNeedTick = true
  self.Type = Table_CameraInstance.ActionType
  self.NextTableConfigID = Table_CameraInstance.NextCameraInstanceID or -1
  if Table_CameraInstance.DisableSystemFunctionType then
    self:_UpdateSystemDisableState(Table_CameraInstance.DisableSystemFunctionType)
  elseif Table_CameraInstance.DisableInputType then
    self:_UpdateSystemDisableState(self.DisabledSystemFunctionTypeConfigMap[Table_CameraInstance.DisableInputType])
    if Table_CameraInstance.DisableInputType == _SP.DataManager.DataEnumTypeConfig.ECameraActionDisableType.CanWalk then
      self:_SetCanWalkEnable(true)
    elseif Table_CameraInstance.DisableInputType == _SP.DataManager.DataEnumTypeConfig.ECameraActionDisableType.Default then
      self:_SetCanWalkEnable(false)
    end
  else
    self:_StopAllSystemDisableState()
  end
  if Table_CameraInstance.bHideHUD then
    self:SwitchHUDSystemGroup()
  else
    self:ExitHUDSystemGroupSwitcherHandle()
  end
  self:Call_LookAtFollowCameraMode(false)
  if Table_CameraInstance.ActionType == _SP.DataManager.DataEnumTypeConfig.ECameraActionType.AnimCameraSinglePoint then
    local Table_CameraConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskSinglePointAnimCamera, Table_CameraInstance.ParamID)
    if not Table_CameraConfig then
      self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionFromTableConfig Table_CameraConfig is nil for TableConfigID : %d", self.TableConfigID)
      self:MarkActionEarlyReturned()
      return
    end
    self:PlayAnimCameraBySinglePointFromConfig(Table_CameraConfig)
  elseif Table_CameraInstance.ActionType == _SP.DataManager.DataEnumTypeConfig.ECameraActionType.CameraFocusTarget then
    local Table_CameraConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskFocusCamera, Table_CameraInstance.ParamID)
    if not Table_CameraConfig then
      self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionFromTableConfig Table_CameraConfig is nil for TableConfigID : %d", self.TableConfigID)
      self:MarkActionEarlyReturned()
      return
    end
    self:CameraFocusInteractingInstance(Table_CameraConfig)
  elseif Table_CameraInstance.ActionType == _SP.DataManager.DataEnumTypeConfig.ECameraActionType.CameraFocusLocation then
    local Table_CameraConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskFocusCamera, Table_CameraInstance.ParamID)
    if not Table_CameraConfig then
      self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionFromTableConfig Table_CameraConfig is nil for TableConfigID : %d", self.TableConfigID)
      self:MarkActionEarlyReturned()
      return
    end
    self:CameraFocusLocation(Table_CameraConfig)
  elseif Table_CameraInstance.ActionType == _SP.DataManager.DataEnumTypeConfig.ECameraActionType.CameraFocusRotation then
    local Table_CameraConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskFocusCamera, Table_CameraInstance.ParamID)
    if not Table_CameraConfig then
      self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionFromTableConfig Table_CameraConfig is nil for TableConfigID : %d", self.TableConfigID)
      self:MarkActionEarlyReturned()
      return
    end
    self:CameraFocusRotation(Table_CameraConfig)
  else
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionFromTableConfig CameraActionType is not support for TableConfigID : %d", self.TableConfigID)
    self:MarkActionEarlyReturned()
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UIBlackFadeTimerEnd()
  if self.bNeedUIBlackFadeOut then
    self:Call_BlackFadeOut(self.UIBlackFadeBlendTime)
    self.bNeedUIBlackFadeOut = false
  end
  self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UIBlackFadeTimerEnd Called, CurrentCameraActionState : %d", self.CurrentCameraActionState)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:LastCameraActionStateEnd()
  self.bNeedUpdateCameraAction = true
  self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:LastCameraActionStateEnd Called, CurrentCameraActionState : %d", self.CurrentCameraActionState)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionState()
  self:ResetCameraActionStateData()
  if self.CurrentCameraActionStateIndex > #self.CameraActionStateInfoList then
    self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionState Camera action state list is end")
    self:CheckNextCameraInstance()
    return
  end
  local CurrentStateInfo = self.CameraActionStateInfoList[self.CurrentCameraActionStateIndex]
  if not CurrentStateInfo then
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionState CurrentStateInfo is nil for index : %d", self.CurrentCameraActionStateIndex)
    self:MarkActionEarlyReturned()
    return
  end
  local Duration = CurrentStateInfo.Duration or 0
  while 0 == Duration and CurrentStateInfo.bContinueNextState do
    self.CurrentCameraActionState = CurrentStateInfo.State
    self.CurrentCameraActionStateIndex = self.CurrentCameraActionStateIndex + 1
    if CurrentStateInfo.Function then
      CurrentStateInfo.Function(self, table.unpack(CurrentStateInfo.Params))
    end
    if self.CurrentCameraActionStateIndex > #self.CameraActionStateInfoList then
      self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionState Camera action state list is end")
      self:CheckNextCameraInstance()
      return
    end
    CurrentStateInfo = self.CameraActionStateInfoList[self.CurrentCameraActionStateIndex]
    if not CurrentStateInfo then
      self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionState CurrentStateInfo is nil for index : %d", self.CurrentCameraActionStateIndex)
      self:MarkActionEarlyReturned()
      return
    end
    Duration = CurrentStateInfo.Duration or 0
  end
  self.CurrentCameraActionState = CurrentStateInfo.State
  self.CurrentCameraActionStateIndex = self.CurrentCameraActionStateIndex + 1
  if CurrentStateInfo.Function then
    CurrentStateInfo.Function(self, table.unpack(CurrentStateInfo.Params))
  end
  if Duration > 0 then
    self.TimerEvent_CameraDuration:Reset()
    self.TimerEvent_CameraDuration:Start(false, Duration)
  else
    self.bNeedUpdateCameraAction = true
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:PlayAnimCameraBySinglePointFromConfig(Table_CameraInstanceConfig)
  if not self.bUIBlackFadeDisable then
    self.UIBlackFadeInTime = Table_CameraInstanceConfig.BlackFadeBlendInTime or 0
    self.UIBlackFadeOutTime = Table_CameraInstanceConfig.BlackFadeBlendOutTime or 0
  end
  local FOV = Table_CameraInstanceConfig.FOV or 90
  local BlendInTime = Table_CameraInstanceConfig.BlendInTime or 0
  local BlendOutTime = Table_CameraInstanceConfig.BlendOutTime or 0
  if self.UIBlackFadeInTime > 0 then
    self:Call_BlackFadeIn(self.UIBlackFadeBlendTime, self.UIBlackFadeInTime)
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.BlackFadeIn,
      Duration = self.UIBlackFadeBlendTime,
      Function = nil,
      Params = {
        self.UIBlackFadeBlendTime,
        self.UIBlackFadeInTime
      }
    }
  end
  local bWaitOrbCameraCurveLoaded = false
  if Table_CameraInstanceConfig.DT_CommonOrbCameraID then
    bWaitOrbCameraCurveLoaded = true
    self:TryUnloadOrbCameraCurve()
    self.OrbCameraLoadId = Table_CameraInstanceConfig.DT_CommonOrbCameraID
    if not self.CommonOrbCameraCurveLoadedDelegateId then
      self.CommonOrbCameraCurveLoadedDelegateId = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnCommonOrbCameraCurveLoaded, self, self.OnCommonOrbCameraCurveLoaded)
    end
    local BaseTransform
    if Table_CameraInstanceConfig.RelativeCommonOrbCamera then
      if 1 == Table_CameraInstanceConfig.RelativeCommonOrbCamera then
        BaseTransform = _SP.TypeConversion.NewTransform(Table_CameraInstanceConfig.RelativeLocation, Table_CameraInstanceConfig.RelativeRotation)
      elseif 2 == Table_CameraInstanceConfig.RelativeCommonOrbCamera then
        local RoleManager = self.ParentSubModule:GetOtherSubModule("RoleManager")
        if RoleManager then
          local X, Y, Z = RoleManager:GetCurrentCharacterLocation()
          local Pitch, Yaw, Roll = RoleManager:GetCharacterRotation()
          BaseTransform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(X, Y, Z), _SP.BaseType.FRotator:new(Pitch, Yaw, Roll))
        end
      end
    end
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.Playing,
      Duration = (Table_CameraInstanceConfig.Duration or 0) + BlendInTime,
      Function = self.Call_ActivateCommonOrbCamera,
      Params = {
        BaseTransform,
        BlendInTime,
        BlendOutTime
      }
    }
  else
    local EndTransform = _SP.TypeConversion.NewTransform(Table_CameraInstanceConfig.WorldLocation, Table_CameraInstanceConfig.WorldRotation)
    local PlayLocationTransform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(0, 0, 0), _SP.BaseType.FRotator:new(0, 0, 0))
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.Playing,
      Duration = (Table_CameraInstanceConfig.Duration or 0) + BlendInTime,
      Function = self.Call_ActivateAnimCameraBySinglePoint,
      Params = {
        PlayLocationTransform,
        FOV,
        EndTransform,
        BlendInTime,
        BlendOutTime
      }
    }
  end
  if self.UIBlackFadeOutTime > 0 then
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.BlackFadeIn,
      Duration = self.UIBlackFadeBlendTime,
      Function = self.Call_BlackFadeIn,
      Params = {
        self.UIBlackFadeBlendTime,
        self.UIBlackFadeOutTime
      }
    }
  end
  if not bWaitOrbCameraCurveLoaded then
    if self.NextTableConfigID <= 0 then
      if Table_CameraInstanceConfig.EndWorldRotation then
        local RotationArray = _SP.SPUtil.split(Table_CameraInstanceConfig.EndWorldRotation, "$", true)
        local Pitch = tonumber(RotationArray[1]) or 0
        local Yaw = tonumber(RotationArray[2]) or 0
        local Roll = tonumber(RotationArray[3]) or 0
        local ResetRotation = _SP.BaseType.FRotator:new(Pitch, Yaw, Roll)
        self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
          State = CameraActionState.Deactivate,
          Duration = 0,
          Function = self.Call_ResetCameraRotation,
          bContinueNextState = true,
          Params = {ResetRotation, true}
        }
      else
        local _, ResetRotation = next(self.ResetCameraRotationSaveList)
        if ResetRotation then
          self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
            State = CameraActionState.Deactivate,
            Duration = 0,
            Function = self.Call_ResetCameraRotation,
            bContinueNextState = true,
            Params = {ResetRotation, true}
          }
        end
      end
      self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
        State = CameraActionState.Deactivate,
        Duration = BlendOutTime,
        Function = self.Call_DeactivateAnimCameraBySinglePoint,
        Params = {}
      }
    end
    if self.bWaitForDismount then
      self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:PlayAnimCameraBySinglePointFromConfig bWaitForDismount is true")
      return
    end
    self:UpdateCameraActionState()
  else
    if self.NextTableConfigID <= 0 then
      self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
        State = CameraActionState.Deactivate,
        Duration = BlendOutTime,
        Function = self.Call_DeactivateCommonOrbCamera,
        Params = {}
      }
    end
    _SP.CameraSystem:PreLoadCommonOrbCameraCurve(self.OrbCameraLoadId, self.PreLoadCommonOrbCameraCurveCallback, "s_CSM_CAI_TaskCameraActionInstanceManagerSystem")
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:PreLoadCommonOrbCameraCurveCallback(_, bSuccess)
  _SP.Logger.Log(string.format("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:PlayAnimCameraBySinglePointFromConfig, bSuccess=%s", tostring(bSuccess)))
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CameraFocusInteractingInstance(Table_CameraInstanceConfig)
  if not Table_CameraInstanceConfig.FocusNPCID or Table_CameraInstanceConfig.FocusNPCID <= 0 then
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CameraFocusInteractingInstance FocusNPCID is invalid for TableConfigID : %d", Table_CameraInstanceConfig.ID)
    self:MarkActionEarlyReturned()
    return
  end
  local FunctionalNPCID = Table_CameraInstanceConfig.FocusNPCID
  local BlendInTime = Table_CameraInstanceConfig.BlendInTime or 0.5
  local Socket = ""
  self.AdditiveCameraName = Table_CameraInstanceConfig.AdditiveCameraName or ""
  local LookAtConfigType = Table_CameraInstanceConfig.LookAtType and Table_CameraInstanceConfig.LookAtType or LookAtType.FollowCamera
  local bDisableLookAt = LookAtConfigType == LookAtType.Disable
  if LookAtConfigType == LookAtType.Disable then
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.Playing,
      Duration = 0,
      Function = self.Call_DisableLookAt,
      Params = {true},
      bContinueNextState = true
    }
  elseif LookAtConfigType == LookAtType.FollowCamera then
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.Playing,
      Duration = 0,
      Function = self.Call_LookAtFollowCameraMode,
      Params = {true},
      bContinueNextState = true
    }
  end
  self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
    State = CameraActionState.Playing,
    Duration = (Table_CameraInstanceConfig.Duration or 0) + BlendInTime,
    Function = self.Call_ActivateCameraFocusTarget,
    Params = {
      BlendInTime,
      FunctionalNPCID,
      Socket,
      nil
    }
  }
  self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
    State = CameraActionState.Deactivate,
    Duration = 0,
    Function = self.Call_DeactivateCameraFocus,
    Params = {}
  }
  if Table_CameraInstanceConfig.NeedReset and 1 == Table_CameraInstanceConfig.NeedReset then
    self:AddCameraPendingFocusRotationReset(Table_CameraInstanceConfig.ResetBlendInTime or BlendInTime)
  end
  if bDisableLookAt then
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.Playing,
      Duration = 0,
      Function = self.Call_DisableLookAt,
      Params = {false},
      bContinueNextState = true
    }
  end
  if self.bWaitForDismount then
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CameraFocusInteractingInstance bWaitForDismount is true")
    return
  end
  self:UpdateCameraActionState()
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CameraFocusRotation(Table_CameraInstanceConfig)
  if Table_CameraInstanceConfig.FocusRotation then
    local BlendInTime = Table_CameraInstanceConfig.BlendInTime or 0.5
    local LookAtConfigType = Table_CameraInstanceConfig.LookAtType and Table_CameraInstanceConfig.LookAtType or LookAtType.FollowCamera
    local bDisableLookAt = LookAtConfigType == LookAtType.Disable
    if LookAtConfigType == LookAtType.Disable then
      self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
        State = CameraActionState.Playing,
        Duration = 0,
        Function = self.Call_DisableLookAt,
        Params = {true},
        bContinueNextState = true
      }
    elseif LookAtConfigType == LookAtType.FollowCamera then
      self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
        State = CameraActionState.Playing,
        Duration = 0,
        Function = self.Call_LookAtFollowCameraMode,
        Params = {true},
        bContinueNextState = true
      }
    end
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.Playing,
      Duration = (Table_CameraInstanceConfig.Duration or 0) + BlendInTime,
      Function = self.Call_ActivateCameraFocusWorldRotation,
      Params = {
        BlendInTime,
        Table_CameraInstanceConfig.FocusRotation,
        nil
      }
    }
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.Deactivate,
      Duration = 0,
      Function = self.Call_DeactivateCameraFocus,
      Params = {}
    }
    if Table_CameraInstanceConfig.NeedReset and 1 == Table_CameraInstanceConfig.NeedReset then
      self:AddCameraPendingFocusRotationReset(Table_CameraInstanceConfig.ResetBlendInTime or BlendInTime)
    end
    if bDisableLookAt then
      self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
        State = CameraActionState.Playing,
        Duration = 0,
        Function = self.Call_DisableLookAt,
        Params = {false},
        bContinueNextState = true
      }
    end
    self.AdditiveCameraName = Table_CameraInstanceConfig.AdditiveCameraName or ""
  else
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CameraFocusLocation TargetLocation is nil for TableConfigID : %d", Table_CameraInstanceConfig.ID)
    self:MarkActionEarlyReturned()
    return
  end
  if self.bWaitForDismount then
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CameraFocusRotation bWaitForDismount is true")
    return
  end
  self:UpdateCameraActionState()
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CameraFocusLocation(Table_CameraInstanceConfig)
  if Table_CameraInstanceConfig.FocusLocation then
    local BlendInTime = Table_CameraInstanceConfig.BlendInTime or 0.5
    self.AdditiveCameraName = Table_CameraInstanceConfig.AdditiveCameraName or ""
    local LookAtConfigType = Table_CameraInstanceConfig.LookAtType and Table_CameraInstanceConfig.LookAtType or LookAtType.FollowCamera
    local bDisableLookAt = LookAtConfigType == LookAtType.Disable
    if LookAtConfigType == LookAtType.Disable then
      self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
        State = CameraActionState.Playing,
        Duration = 0,
        Function = self.Call_DisableLookAt,
        Params = {true},
        bContinueNextState = true
      }
    elseif LookAtConfigType == LookAtType.FollowCamera then
      self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
        State = CameraActionState.Playing,
        Duration = 0,
        Function = self.Call_LookAtFollowCameraMode,
        Params = {true},
        bContinueNextState = true
      }
    end
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.Playing,
      Duration = (Table_CameraInstanceConfig.Duration or 0) + BlendInTime,
      Function = self.Call_ActivateCameraFocusTargetLocation,
      Params = {
        BlendInTime,
        Table_CameraInstanceConfig.FocusLocation,
        nil
      }
    }
    self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
      State = CameraActionState.Deactivate,
      Duration = 0,
      Function = self.Call_DeactivateCameraFocus,
      Params = {}
    }
    if Table_CameraInstanceConfig.NeedReset and 1 == Table_CameraInstanceConfig.NeedReset then
      self:AddCameraPendingFocusRotationReset(Table_CameraInstanceConfig.ResetBlendInTime or BlendInTime)
    end
    if bDisableLookAt then
      self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
        State = CameraActionState.Playing,
        Duration = 0,
        Function = self.Call_DisableLookAt,
        Params = {false},
        bContinueNextState = true
      }
    end
  else
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CameraFocusLocation TargetLocation is nil for TableConfigID : %d", Table_CameraInstanceConfig.ID)
    self:MarkActionEarlyReturned()
    return
  end
  if self.bWaitForDismount then
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CameraFocusLocation bWaitForDismount is true")
    return
  end
  self:UpdateCameraActionState()
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:AddCameraPendingFocusRotationReset(BlendInTime)
  if self.NextTableConfigID <= 0 then
    local _, ResetRotation = next(self.ResetCameraRotationSaveList)
    if ResetRotation then
      self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
        State = CameraActionState.Deactivate,
        Duration = BlendInTime,
        Function = self.Call_ActivateCameraFocusWorldRotation,
        Params = {BlendInTime, ResetRotation}
      }
    end
  end
  self.CameraActionStateInfoList[#self.CameraActionStateInfoList + 1] = {
    State = CameraActionState.Deactivate,
    Duration = 0,
    Function = self.Call_DeactivateCameraFocus,
    Params = {}
  }
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:OnCommonOrbCameraCurveLoaded(OrbCameraLoadId)
  if self.OrbCameraLoadId then
    if self.OrbCameraLoadId == OrbCameraLoadId then
      self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:OnCommonOrbCameraCurveLoaded Activate Common Orb Camera for OrbCameraLoadId : %d", OrbCameraLoadId)
      self:UpdateCameraActionState()
    else
      self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:OnCommonOrbCameraCurveLoaded OrbCameraLoadId : %d is not match for waiting OrbCameraLoadId : %d", OrbCameraLoadId, self.OrbCameraLoadId)
    end
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_BlackFadeIn(FadeInTime, TimerDuration)
  self.bNeedUIBlackFadeOut = true
  self.TimerEvent_UIBlackFade:Reset()
  self.TimerEvent_UIBlackFade:Start(false, TimerDuration)
  self.BlackBoardTransitionID = _SP.UIManager:StartTransition(1, FadeInTime, "s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_BlackFadeIn")
  self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_BlackFadeIn Called, FadeInTime : %f", FadeInTime)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_BlackFadeOut(FadeOutTime)
  if self.BlackBoardTransitionID then
    _SP.UIManager:EndTransition(self.BlackBoardTransitionID, FadeOutTime, "s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_BlackFadeOut")
  end
  self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_BlackFadeOut Called, FadeOutTime : %f", FadeOutTime)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_ActivateAnimCameraBySinglePoint(PlayLocationTransform, FOV, StartTransform, BlendInTime, BlendOutTime)
  self.CameraSystemActiveId = _SP.CameraSystem:ActivateAnimCameraBySinglePoint(PlayLocationTransform, FOV, StartTransform, BlendInTime, BlendOutTime)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_ResetCameraRotation(WorldRotation, bWorldSpace)
  _SP.CameraSystem:ResetCameraRotation(_SP.TypeConversion.toUERotator(WorldRotation), bWorldSpace)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_ActivateCameraFocusTarget(BlendInTime, FunctionalNPCID, Socket, RotationLagSpeed)
  local FunctionalNPCSubModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if not FunctionalNPCSubModule then
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_ActivateCameraFocusTarget FunctionalNPCSubModule is nil")
    return
  end
  local InteractingObjectID = FunctionalNPCSubModule:GetInteractingObjectInstanceID(FunctionalNPCID)
  local SM_BW_InteractingObject = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  if not SM_BW_InteractingObject then
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_ActivateCameraFocusTarget SM_BW_InteractingObject is nil")
    return
  end
  local TargetActor = SM_BW_InteractingObject:GetInteractingObjectActor(InteractingObjectID)
  if not TargetActor then
    self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_ActivateCameraFocusTarget TargetActor is nil for FunctionalNPCID : %d, TableConfigID : %d", FunctionalNPCID, self.TableConfigID)
    return
  end
  local BlendInConfig = UE.FSPCameraBlendParamSimple()
  BlendInConfig.BlendTime = BlendInTime
  BlendInConfig.BlendEasingFuncOption = 5
  self.CameraSystemActiveId = _SP.CameraSystem:ActivateCameraFocusTarget(BlendInConfig, TargetActor, Socket, RotationLagSpeed)
  if self.AdditiveCameraName ~= "" then
    self.AdditiveCameraID = _SP.CameraSystem:ActivateAdditiveCameraByName(self.AdditiveCameraName)
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_ActivateCameraFocusTargetLocation(BlendInTime, TargetLocation, RotationLagSpeed)
  local BlendInConfig = UE.FSPCameraBlendParamSimple()
  BlendInConfig.BlendTime = BlendInTime
  BlendInConfig.BlendEasingFuncOption = 5
  self.CameraSystemActiveId = _SP.CameraSystem:ActivateCameraFocusTargetLocation(BlendInConfig, _SP.TypeConversion.toUEVector(TargetLocation), RotationLagSpeed)
  if self.AdditiveCameraName ~= "" then
    self.AdditiveCameraID = _SP.CameraSystem:ActivateAdditiveCameraByName(self.AdditiveCameraName)
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_ActivateCameraFocusWorldRotation(BlendInTime, TargetRotation, RotationLagSpeed)
  local BlendInConfig = UE.FSPCameraBlendParamSimple()
  BlendInConfig.BlendTime = BlendInTime
  BlendInConfig.BlendEasingFuncOption = 5
  self.CameraSystemActiveId = _SP.CameraSystem:ActivateCameraFocusWorldRotation(BlendInConfig, _SP.TypeConversion.toUERotator(TargetRotation), RotationLagSpeed)
  if self.AdditiveCameraName ~= "" then
    self.AdditiveCameraID = _SP.CameraSystem:ActivateAdditiveCameraByName(self.AdditiveCameraName)
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_ActivateCommonOrbCamera(BaseTransform, BlendInTime, BlendOutTime)
  if self.OrbCameraLoadId then
    if BaseTransform then
      self.CameraSystemActiveId = _SP.CameraSystem:ActivateCommonOrbCameraWithBaseTransform(self.OrbCameraLoadId, BaseTransform, BlendInTime, BlendOutTime)
    else
      self.CameraSystemActiveId = _SP.CameraSystem:ActivateCommonOrbCamera(self.OrbCameraLoadId, BlendInTime, BlendOutTime)
    end
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_DeactivateAnimCameraBySinglePoint()
  if self.CameraSystemActiveId then
    self.CameraSystemActiveId = _SP.CameraSystem:DeactivateAnimCamera(self.CameraSystemActiveId)
    self.CameraSystemActiveId = nil
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_DeactivateCameraFocus()
  if self.CameraSystemActiveId then
    self.CameraSystemActiveId = _SP.CameraSystem:DeactivateCameraFocus(self.CameraSystemActiveId)
    self.CameraSystemActiveId = nil
  end
  if self.AdditiveCameraID then
    _SP.CameraSystem:DeactivateAdditiveCamera(self.AdditiveCameraID)
    self.AdditiveCameraID = nil
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_DeactivateCommonOrbCamera()
  if self.CameraSystemActiveId then
    _SP.CameraSystem:DeactivateCommonOrbCamera(self.CameraSystemActiveId)
    self.CameraSystemActiveId = nil
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:TryUnloadOrbCameraCurve()
  if self.OrbCameraLoadId then
    _SP.CameraSystem:UnLoadCommonOrbCameraCurve(self.OrbCameraLoadId)
    self.OrbCameraLoadId = nil
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:TryDeactivateCamera()
  if not self.CameraSystemActiveId then
    return
  end
  self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:TryDeactivateCamera")
  if self.Type == _SP.DataManager.DataEnumTypeConfig.ECameraActionType.AnimCameraSinglePoint then
    self:Call_DeactivateAnimCameraBySinglePoint()
  elseif self.Type == _SP.DataManager.DataEnumTypeConfig.ECameraActionType.CameraFocusLocation or self.Type == _SP.DataManager.DataEnumTypeConfig.ECameraActionType.CameraFocusRotation or self.Type == _SP.DataManager.DataEnumTypeConfig.ECameraActionType.CameraFocusTarget then
    self:Call_DeactivateCameraFocus()
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CheckNextCameraInstance()
  if self.NextTableConfigID > 0 then
    if not self.VisitedTableConfigIDSet[self.NextTableConfigID] then
      local NextConfigID = self.NextTableConfigID
      self.NextTableConfigID = -1
      self:UpdateCameraActionFromTableConfig(NextConfigID)
      return
    else
      self:PrintCameraActionInstanceLogWarn("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:CheckNextCameraInstance NextTableConfigID : %d has been visited, may cause loop, so skip to play next camera instance", self.NextTableConfigID)
    end
  end
  self:EndCameraAction()
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:MarkActionEarlyReturned()
  self:EndCameraAction()
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:EndCameraAction()
  self:StopCameraActionInstance()
  self:ExitHUDSystemGroupSwitcherHandle()
  self:UnregisterGroupSwitchFinish()
  self:_StopAllSystemDisableState()
  self:PrintCameraActionInstanceLog("s_CSM_CAI_TaskCameraActionInstanceManagerSystem:EndCameraAction")
  self.ParentSubModule:OnCameraActionEnd()
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_DisableLookAt(bDisable)
  if self.bLookAtDisabled == bDisable then
    return
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if not RoleManager then
    return
  end
  if bDisable then
    self.bLookAtDisabled = true
    RoleManager:RequestLookAtBlendOut(self.LookAtRequestTag)
  else
    self.bLookAtDisabled = false
    RoleManager:RequestLookAtBlendIn(self.LookAtRequestTag)
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:Call_LookAtFollowCameraMode(bFollow)
  if self.bLookAtFollowCameraMode == bFollow then
    return
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if not RoleManager then
    return
  end
  self.bLookAtFollowCameraMode = bFollow
  RoleManager:NotifyFollowCameraMode(bFollow, self.LookAtRequestTag)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:_UpdateUIInputDisable(bDisable)
  if self.bUIInputDisable == bDisable then
    return
  end
  self.bUIInputDisable = bDisable
  if bDisable then
    _SP.UIManager:DisableInput(self.SystemFunctionControlllerReason)
  else
    _SP.UIManager:EnableInput(self.SystemFunctionControlllerReason)
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:_UpdateSystemDisableState(SystemFunctionTypeList)
  if SystemFunctionTypeList and next(SystemFunctionTypeList) then
    local NeedDisableSystemFunctionTypeMap = {}
    local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
    if RoleManagerSubModule and RoleManagerSubModule:IsRidingState() then
      self.bWaitForDismount = true
      self:RegisterVehicleStateChangedSystemStateObserver()
    end
    for i = 1, #SystemFunctionTypeList do
      local SystemFunctionType = SystemFunctionTypeList[i]
      NeedDisableSystemFunctionTypeMap[SystemFunctionType] = true
      if not self.DisabledSystemFunctionTypeMap[SystemFunctionType] then
        _SP.SystemFunctionController:SetSystemFunctionDisable(SystemFunctionType, self.SystemFunctionControlllerReason)
      end
    end
    for SystemFunctionType, _ in pairs(self.DisabledSystemFunctionTypeMap) do
      if not NeedDisableSystemFunctionTypeMap[SystemFunctionType] then
        _SP.SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, self.SystemFunctionControlllerReason)
      end
    end
    self.DisabledSystemFunctionTypeMap = NeedDisableSystemFunctionTypeMap
  else
    self:_StopAllSystemDisableState()
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:_StopAllSystemDisableState()
  for SystemFunctionType, _ in pairs(self.DisabledSystemFunctionTypeMap) do
    _SP.SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, self.SystemFunctionControlllerReason)
  end
  self.DisabledSystemFunctionTypeMap = {}
  self:_SetCanWalkEnable(false)
  self:_UpdateUIInputDisable(false)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:_SetCanWalkEnable(bEnable)
  if self.bCanWalkEnable == bEnable then
    return
  end
  self.bCanWalkEnable = bEnable
  if bEnable then
    _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint, self.SystemFunctionControlllerReason)
    _SP.SystemFunctionController:SetSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.JustWalk, self.SystemFunctionControlllerReason)
  else
    _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint, self.SystemFunctionControlllerReason)
    _SP.SystemFunctionController:StopSystemFunctionEnable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.JustWalk, self.SystemFunctionControlllerReason)
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:SwitchHUDSystemGroup()
  self:UpdateCameraActionDisableOpenUIKeyState(true)
  if not self.SwitchFinishHandle then
    self.SwitchFinishHandle = _SP.SystemFunctionController:RegisterSwitchFinishDelegate(self, self.OnGroupSwitchFinish)
  end
  if not self.SwitcherHandle then
    local UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
    if UIControllerSubModule then
      self.SwitcherHandle = UIControllerSubModule:SetHUDBySystemFunctionGroup("MainHUD_CameraActionHide", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, self.SystemFunctionControlllerReason)
    end
  end
  if self.SwitcherHandle and self.SwitchFinishHandle then
    self:_UpdateUIInputDisable(true)
  else
    self:_UpdateUIInputDisable(false)
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:ExitHUDSystemGroupSwitcherHandle()
  if self.SwitcherHandle then
    local UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
    if UIControllerSubModule then
      UIControllerSubModule:DisableHUDSystemFunctionGroup(self.SwitcherHandle)
    end
    self.SwitcherHandle = nil
    self:UnregisterGroupSwitchFinish()
  end
  self:UpdateCameraActionDisableOpenUIKeyState(false)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UpdateCameraActionDisableOpenUIKeyState(bDisable)
  if self.bDisableOpenUIKey == bDisable then
    return
  end
  self.bDisableOpenUIKey = bDisable
  self.ParentSubModule:OnCameraActionDisableOpenUIKey(bDisable)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:OnGroupSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  if "MainHUD_CameraActionHide" == SystemFunctionGroup_To then
    self:_UpdateUIInputDisable(false)
    self:UnregisterGroupSwitchFinish()
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:UnregisterGroupSwitchFinish()
  if self.SwitchFinishHandle then
    _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self.SwitchFinishHandle)
    self.SwitchFinishHandle = nil
  end
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:GMTest_SetUIBlackFadeDisable(bDisable)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:PrintCameraActionInstanceLog(...)
  _SP.Logger.LogFormat(...)
end

function s_CSM_CAI_TaskCameraActionInstanceManagerSystem:PrintCameraActionInstanceLogWarn(...)
  _SP.Logger.LogWarn(...)
end

return s_CSM_CAI_TaskCameraActionInstanceManagerSystem
