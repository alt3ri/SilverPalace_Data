local s_BW_IIUI_CaseInspectInput = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_IIUI_CaseInspectInput:OnConstruct(waitingList)
  self.GamePadSensitivity = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CaseInspectConfig, "GamePadSensitivity")) or 1
  self.CrosshairSensitivity = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CaseInspectConfig, "GamePadCrosshairSensitivity")) or 20
  self.GamePadInspectExtraSensitivity = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CaseInspectConfig, "GamePadInspectExtraSensitivity")) or 1
  self.MouseSensitivity = 1
  self.bInPrevCamera = false
  self.bInNextCamera = false
end

function s_BW_IIUI_CaseInspectInput:OnInitialize(waitingList)
  self.ECaseInspectInputEnum = self.SubModuleConfig.ECaseInspectInputEnum
  self.InspectItemUISystem = self:GetSubModuleOtherSystem("InspectItemUISystem")
  self.OnUIStateChangeHandle = self.InspectItemUISystem.OnUIStateChangeMultiDelegate:Register(self, self.OnUIStateChange)
  self.CaseInspectModule = self:GetOtherSubModule("CaseInspectModule")
  if not self.CaseInspectModule then
    return
  end
  self.CaseInspectSystem = self.CaseInspectModule:GetSubModuleSystem("CaseInspectSystem")
  self.OnInputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.CurInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.InputHandleList = {}
  if self.InputSystemModule then
    self.InputHandleList[#self.InputHandleList + 1] = self.InputSystemModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.LittleGame, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT, UE.ESPInputTriggerType.Pressed, self, self.OnPressLT)
    self.InputHandleList[#self.InputHandleList + 1] = self.InputSystemModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.LittleGame, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT, UE.ESPInputTriggerType.Released, self, self.OnReleaseLT)
    self.InputHandleList[#self.InputHandleList + 1] = self.InputSystemModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.LittleGame, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT, UE.ESPInputTriggerType.Pressed, self, self.OnPressRT)
    self.InputHandleList[#self.InputHandleList + 1] = self.InputSystemModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.LittleGame, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT, UE.ESPInputTriggerType.Released, self, self.OnReleaseRT)
  end
end

function s_BW_IIUI_CaseInspectInput:OnUnInitialize()
  if self.OnInputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnInputDeviceChangedHandle)
    self.OnInputDeviceChangedHandle = nil
  end
  if self.OnUIStateChangeHandle then
    self.InspectItemUISystem.OnUIStateChangeMultiDelegate:UnRegister(self.OnUIStateChangeHandle)
  end
  for _, Handle in ipairs(self.InputHandleList) do
    self.InputSystemModule:UnBindLogicKeyEvent(Handle)
  end
  self.InputHandleList = {}
end

function s_BW_IIUI_CaseInspectInput:OnActive()
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_BW_IIUI_CaseInspectInput:OnClear(waitingList)
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
end

function s_BW_IIUI_CaseInspectInput:OnInputDeviceChanged(InputDevice)
  self:ResetTrackCamera()
  self.CurInputDevice = InputDevice
end

function s_BW_IIUI_CaseInspectInput:OnZoomButtonPress()
  if self.CaseInspectSystem.CurrentActiveCaseInspectInstance ~= nil then
    _SP.AudioUtil.PlayAudioAt2DSync(14302)
    self.CaseInspectSystem.CurrentActiveCaseInspectInstance:TriggerZoom(true)
  end
end

function s_BW_IIUI_CaseInspectInput:OnZoomButtonRelease()
  if not self.CaseInspectSystem then
    return
  end
  if self.CaseInspectSystem.CurrentActiveCaseInspectInstance ~= nil then
    _SP.AudioUtil.PlayAudioAt2DSync(14303)
    self.CaseInspectSystem.CurrentActiveCaseInspectInstance:TriggerZoom(false)
  end
end

function s_BW_IIUI_CaseInspectInput:TryPressZoomButton()
  local CurUIState = self.InspectItemUISystem:GetCurUIState()
  local InputMap = self.SubModuleConfig.CaseInspectStateInputMap[CurUIState]
  if not InputMap or not InputMap[self.ECaseInspectInputEnum.ZoomCamera] then
    return
  end
  self:OnZoomButtonPress()
end

function s_BW_IIUI_CaseInspectInput:TryReleaseZoomButton()
  local CurUIState = self.InspectItemUISystem:GetCurUIState()
  local InputMap = self.SubModuleConfig.CaseInspectStateInputMap[CurUIState]
  if not InputMap or not InputMap[self.ECaseInspectInputEnum.ZoomCamera] then
    return
  end
  self:OnZoomButtonRelease()
end

local TempCrosshairVector2D = UE.FVector2D(0, 0)

function s_BW_IIUI_CaseInspectInput:MoveCrosshair(Axis)
  local Controller_CrosshairPanel = self.ViewModel:GetWidgetLuaObject("UMG_BW_IIUI_CrosshairPanel")
  if not Controller_CrosshairPanel or self.InspectItemUISystem.bInHideUI then
    return
  end
  TempCrosshairVector2D.X = Axis.X * self.CrosshairSensitivity
  TempCrosshairVector2D.Y = Axis.Y * self.CrosshairSensitivity
  Controller_CrosshairPanel:MoveCrosshair(TempCrosshairVector2D)
end

function s_BW_IIUI_CaseInspectInput:MoveHiddenToolCrosshair(Axis)
  local Controller_CrosshairPanel = self.ViewModel:GetWidgetLuaObject("UMG_BW_IIUI_CrosshairPanel")
  if not Controller_CrosshairPanel or self.InspectItemUISystem.bInHideUI then
    return
  end
  TempCrosshairVector2D.X = Axis.X * self.CrosshairSensitivity
  TempCrosshairVector2D.Y = Axis.Y * self.CrosshairSensitivity
  Controller_CrosshairPanel:MoveHiddenToolCrosshair(TempCrosshairVector2D)
end

function s_BW_IIUI_CaseInspectInput:TryClickClue()
  local CurFocusClueID = self.InspectItemUISystem:GetCurFocusClueID()
  _SP.Logger.Log("s_BW_IIUI_CaseInspectInput:TryClickClue", "CurFocusClueID is", CurFocusClueID)
  if CurFocusClueID and not self.InspectItemUISystem.bInHideUI then
    self.InspectItemUISystem:ClickedCluePoint(CurFocusClueID)
  end
end

function s_BW_IIUI_CaseInspectInput:TryPressClue()
  local CurFocusClueID = self.InspectItemUISystem:GetCurFocusClueID()
  if CurFocusClueID and not self.InspectItemUISystem.bInHideUI then
    self.InspectItemUISystem:SetCluePressed(CurFocusClueID)
  end
end

function s_BW_IIUI_CaseInspectInput:SwitchFocusClue(Axis)
  local Controller_InspectItem = self.ViewModel:GetWidgetLuaObject("UMG_BW_IIUI_InspectItem_New")
  if not Controller_InspectItem then
    return
  end
  local bIsLeft = false
  if math.abs(Axis.X) < 0.1 then
    return
  end
  if Axis.X < 0 then
    bIsLeft = true
  else
    bIsLeft = false
  end
  Controller_InspectItem:TrySwitchFocusClue(bIsLeft)
end

local TempVector2D = UE.FVector2D(0, 0)

function s_BW_IIUI_CaseInspectInput:TryRotateItem(Axis)
  TempVector2D.X = Axis.X * self.GamePadInspectExtraSensitivity
  TempVector2D.Y = Axis.Y * self.GamePadInspectExtraSensitivity
  self.CaseInspectModule:SetRotVect2D(TempVector2D)
end

function s_BW_IIUI_CaseInspectInput:TryMoveCamera(Axis)
  if 2 == self.CurInputDevice or 3 == self.CurInputDevice then
    local TempAxis = UE.UKismetMathLibrary.Normal2D(Axis)
    if math.abs(TempAxis.X) < 0.5 then
      TempAxis.X = 0
    end
    if math.abs(TempAxis.Y) < 0.5 then
      TempAxis.Y = 0
    end
    TempVector2D.X = TempAxis.X
    TempVector2D.Y = TempAxis.Y
  else
    TempVector2D.X = Axis.X
    TempVector2D.Y = Axis.Y
  end
  if self.InspectItemUISystem:GetCurCameraMode() == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera then
    if 0 ~= TempVector2D.Y and 1 == self.CurInputDevice and self.InspectItemUISystem.bInHideUI then
      self.InspectItemUISystem:ShowUI()
    end
    TempVector2D.Y = 0
  end
  self.CaseInspectModule:OnHoldMoveKey(TempVector2D)
end

local PrevCameraVector2D = UE.FVector2D(-1, 0)
local NextCameraVector2D = UE.FVector2D(1, 0)

function s_BW_IIUI_CaseInspectInput:TryPrevCamera(bIsTrigger)
  if bIsTrigger then
    if 2 == self.CurInputDevice then
      self.bInPrevCamera = true
    else
      self.CaseInspectModule:OnHoldMoveKey(PrevCameraVector2D)
    end
  else
    self.bInPrevCamera = false
  end
end

function s_BW_IIUI_CaseInspectInput:TryNextCamera(bIsTrigger)
  if bIsTrigger then
    if 2 == self.CurInputDevice then
      self.bInNextCamera = true
    else
      self.CaseInspectModule:OnHoldMoveKey(NextCameraVector2D)
    end
  else
    self.bInNextCamera = false
  end
end

function s_BW_IIUI_CaseInspectInput:ResetTrackCamera()
  self.bInPrevCamera = false
  self.bInNextCamera = false
end

function s_BW_IIUI_CaseInspectInput:OnUIStateChange()
  self:ResetTrackCamera()
end

function s_BW_IIUI_CaseInspectInput:OnPressLT()
  if _SP.SystemFunctionController:IsActiveGroup("CommonDialog") then
    return
  end
  self:CheckInput(true, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT, 0, 0, UE.FVector2D(0, 0), 0)
end

function s_BW_IIUI_CaseInspectInput:OnReleaseLT()
  if _SP.SystemFunctionController:IsActiveGroup("CommonDialog") then
    return
  end
  self:CheckInput(false, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT, 0, 0, UE.FVector2D(0, 0), 0)
end

function s_BW_IIUI_CaseInspectInput:OnPressRT()
  if _SP.SystemFunctionController:IsActiveGroup("CommonDialog") then
    return
  end
  self:CheckInput(true, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT, 0, 0, UE.FVector2D(0, 0), 0)
end

function s_BW_IIUI_CaseInspectInput:OnReleaseRT()
  if _SP.SystemFunctionController:IsActiveGroup("CommonDialog") then
    return
  end
  self:CheckInput(false, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT, 0, 0, UE.FVector2D(0, 0), 0)
end

function s_BW_IIUI_CaseInspectInput:OnFastCoreTick(DeltaTime)
  if _SP.SystemFunctionController:IsActiveGroup("CommonDialog") then
    return
  end
  if 1 == self.CurInputDevice then
    local Pos = UE.UWidgetLayoutLibrary.GetMousePositionOnViewport(_SP.GetWorld())
    self:TrySetCameraWave(Pos)
  elseif 2 == self.CurInputDevice then
    if self.bInPrevCamera then
      self.CaseInspectModule:OnHoldMoveKey(PrevCameraVector2D)
    end
    if self.bInNextCamera then
      self.CaseInspectModule:OnHoldMoveKey(NextCameraVector2D)
    end
  end
end

local TempMouseOffset = UE.FVector2D(0, 0)

function s_BW_IIUI_CaseInspectInput:TrySetCameraWave(Pos)
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld()) / UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  local ViewportCenterPos = ViewportSize / 2
  TempMouseOffset.X = math.min(math.max((Pos.X - ViewportCenterPos.X) / ViewportCenterPos.X, -1), 1)
  TempMouseOffset.Y = -math.min(math.max((Pos.Y - ViewportCenterPos.Y) / ViewportCenterPos.Y, -1), 1)
  self:SetCameraWave(TempMouseOffset)
end

function s_BW_IIUI_CaseInspectInput:SetCameraWave(Axis)
  self.CaseInspectModule:SetCameraWave(Axis)
end

function s_BW_IIUI_CaseInspectInput:CheckInput(bIsTrigger, InputLogicKey, StackIndex, RootIndex, MoveVec, NavInputKey)
  if not self:CheckInputValidInPlatform(InputLogicKey) then
    return false
  end
  local CaseInputInputActionEnum = self:GetDesiredCaseInputInputActionEnum(InputLogicKey, MoveVec)
  if nil == CaseInputInputActionEnum then
    return false
  end
  if CaseInputInputActionEnum == self.ECaseInspectInputEnum.MoveCamera or CaseInputInputActionEnum == self.ECaseInspectInputEnum.MoveCameraInViewport then
    self:TryMoveCamera(MoveVec)
  elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.ZoomCamera then
    if bIsTrigger then
      self:OnZoomButtonPress()
    else
      self:OnZoomButtonRelease()
    end
  elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.RotateItem then
    self:TryRotateItem(MoveVec)
  elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.MoveCrosshair then
    self:MoveCrosshair(MoveVec)
  elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.MoveTool then
    self:MoveHiddenToolCrosshair(MoveVec)
  elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.SwitchFocusClue then
    self:SwitchFocusClue(MoveVec)
  elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.CollectClue then
    if not bIsTrigger then
      self:TryClickClue()
    else
      self:TryPressClue()
    end
  elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.PrevCamera then
    self:TryPrevCamera(bIsTrigger)
  elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.NextCamera then
    self:TryNextCamera(bIsTrigger)
  end
  return true
end

function s_BW_IIUI_CaseInspectInput:GetDesiredCaseInputInputActionEnum(InputLogicKey, MoveVec)
  if not InputLogicKey then
    return nil
  end
  local CurUIState = self.InspectItemUISystem:GetCurUIState()
  local InputMap = self.SubModuleConfig.CaseInspectStateInputMap[CurUIState]
  if not InputMap then
    return nil
  end
  local CaseInspectInputEnumList = self.SubModuleConfig.InputLogicKeyToCaseInspectInputEnum[InputLogicKey]
  if not CaseInspectInputEnumList then
    return nil
  end
  local DesiredCaseInspectInputEnum
  for _, CaseInspectInputEnum in pairs(CaseInspectInputEnumList) do
    if InputMap[CaseInspectInputEnum] and self:CheckInputValid(CaseInspectInputEnum) then
      if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and (CaseInspectInputEnum == self.ECaseInspectInputEnum.PrevCamera or CaseInspectInputEnum == self.ECaseInspectInputEnum.NextCamera) then
        if MoveVec.Y < 0 and CaseInspectInputEnum == self.ECaseInspectInputEnum.PrevCamera then
          DesiredCaseInspectInputEnum = CaseInspectInputEnum
          break
        elseif MoveVec.Y > 0 and CaseInspectInputEnum == self.ECaseInspectInputEnum.NextCamera then
          DesiredCaseInspectInputEnum = CaseInspectInputEnum
          break
        end
      else
        DesiredCaseInspectInputEnum = CaseInspectInputEnum
        break
      end
    end
  end
  if DesiredCaseInspectInputEnum and self.InspectItemUISystem.bInHideUI and not self.SubModuleConfig.HideUIInputMap[DesiredCaseInspectInputEnum] then
    return nil
  end
  return DesiredCaseInspectInputEnum
end

function s_BW_IIUI_CaseInspectInput:CheckInputValid(CaseInspectInputEnum)
  if CaseInspectInputEnum == self.ECaseInspectInputEnum.RotateItem then
    return self.InspectItemUISystem:CanRotateItem()
  elseif CaseInspectInputEnum == self.ECaseInspectInputEnum.MoveCamera then
    return self.InspectItemUISystem:GetCurCameraMode() == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.CylinderCamera
  elseif CaseInspectInputEnum == self.ECaseInspectInputEnum.PrevCamera or CaseInspectInputEnum == self.ECaseInspectInputEnum.NextCamera then
    return self.InspectItemUISystem:GetCurCameraMode() == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera
  end
  return true
end

function s_BW_IIUI_CaseInspectInput:GetOperationTipList()
  local CurUIState = self.InspectItemUISystem:GetCurUIState()
  local InputMap = self.SubModuleConfig.CaseInspectStateInputMap[CurUIState]
  if not InputMap then
    return {}, {}
  end
  local OperationTipList_KeyBoard = {}
  local OperationTipList_Gamepad = {}
  local ShouldShowOperation = {}
  for CaseInputInputActionEnum, DesiredInputDevice in pairs(InputMap) do
    if self:CheckInputValid(CaseInputInputActionEnum) then
      ShouldShowOperation[#ShouldShowOperation + 1] = CaseInputInputActionEnum
    end
  end
  table.sort(ShouldShowOperation, function(a, b)
    return a < b
  end)
  for _, CaseInputInputActionEnum in pairs(ShouldShowOperation) do
    if CaseInputInputActionEnum == self.ECaseInspectInputEnum.MoveCamera then
      OperationTipList_KeyBoard[#OperationTipList_KeyBoard + 1] = {DescID = 1080100016}
      OperationTipList_Gamepad[#OperationTipList_Gamepad + 1] = {DescID = 1080100017}
    elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.ZoomCamera then
      OperationTipList_KeyBoard[#OperationTipList_KeyBoard + 1] = {DescID = 1080100021, NeedHold = true}
      OperationTipList_Gamepad[#OperationTipList_Gamepad + 1] = {DescID = 1080100022}
    elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.RotateItem then
      OperationTipList_KeyBoard[#OperationTipList_KeyBoard + 1] = {DescID = 1080100019}
      OperationTipList_KeyBoard[#OperationTipList_KeyBoard + 1] = {DescID = 1080100018}
      OperationTipList_Gamepad[#OperationTipList_Gamepad + 1] = {DescID = 1080100020}
    elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.MoveCrosshair then
      OperationTipList_Gamepad[#OperationTipList_Gamepad + 1] = {DescID = 1080100012}
    elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.SwitchFocusClue then
      OperationTipList_Gamepad[#OperationTipList_Gamepad + 1] = {DescID = 1080100028}
    elseif CaseInputInputActionEnum == self.ECaseInspectInputEnum.PrevCamera then
      OperationTipList_KeyBoard[#OperationTipList_KeyBoard + 1] = {DescID = 1080100013}
      OperationTipList_Gamepad[#OperationTipList_Gamepad + 1] = {DescID = 1080100015}
      OperationTipList_Gamepad[#OperationTipList_Gamepad + 1] = {DescID = 1080100014}
    end
  end
  return OperationTipList_KeyBoard, OperationTipList_Gamepad
end

function s_BW_IIUI_CaseInspectInput:CheckInputValidInPlatform(InputLogicKey)
  if 1 == self.CurInputDevice then
    return InputLogicKey >= 1 and InputLogicKey <= 68 or InputLogicKey >= 87 and InputLogicKey <= 99
  elseif 2 == self.CurInputDevice then
    return InputLogicKey >= 69 and InputLogicKey <= 86
  end
  return true
end

function s_BW_IIUI_CaseInspectInput:OnMoveKey(LogicKey, MoveVec)
  self:CheckInput(true, LogicKey, 0, 0, MoveVec, 0)
end

return s_BW_IIUI_CaseInspectInput
