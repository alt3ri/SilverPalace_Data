local s_BW_IIUI_ToolSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_IIUI_ToolSystem:OnConstruct(waitingList)
  self.bIsAlternateLightActive = false
end

function s_BW_IIUI_ToolSystem:OnInitialize(waitingList)
  self.CaseInspectModule = self:GetOtherSubModule("CaseInspectModule")
  if not self.CaseInspectModule then
    _SP.Logger.LogError("s_BW_IIUI_ToolSystem: CaseInspectModule is nil")
    return
  end
  self.OnInputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.CurInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  self.OnAlternateLightOpenHandle = self:RegisterAlternateLightOpenBroadcast(self, self.OnAlternateLightActiveOpened)
  self.OnAlternateLightCloseHandle = self:RegisterAlternateLightCloseBroadcast(self, self.OnAlternateLightActiveClosed)
  self.CrosshairPanel_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BW_IIUI_CrosshairPanel")
end

function s_BW_IIUI_ToolSystem:OnInitializeNetworkData(waitingList)
end

function s_BW_IIUI_ToolSystem:OnActive()
  self:RegisterFastCorTick()
end

function s_BW_IIUI_ToolSystem:OnClear(waitingList)
  self:UnRegisterFastCoreTick()
end

function s_BW_IIUI_ToolSystem:OnUnInitialize()
  if self.OnAlternateLightOpenHandle then
    self:UnregisterAlternateLightOpenBroadcast(self.OnAlternateLightOpenHandle)
    self.OnAlternateLightOpenHandle = nil
  end
  if self.OnAlternateLightCloseHandle then
    self:UnregisterAlternateLightCloseBroadcast(self.OnAlternateLightCloseHandle)
    self.OnAlternateLightCloseHandle = nil
  end
  if self.OnInputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnInputDeviceChangedHandle)
    self.OnInputDeviceChangedHandle = nil
  end
end

function s_BW_IIUI_ToolSystem:IsAlternateLightEnabled()
  if not self.CaseInspectModule then
    return false
  end
  return self.CaseInspectModule:IsAlternateLightEnabled()
end

function s_BW_IIUI_ToolSystem:SetAlternateLightActive(bActive)
  if not self.CaseInspectModule then
    return
  end
  if bActive then
    self.CaseInspectModule:OpenAlternateLight()
  else
    self.CaseInspectModule:CloseAlternateLight()
  end
end

function s_BW_IIUI_ToolSystem:IsAlternateLightActive()
  if not self:IsAlternateLightEnabled() then
    return false
  end
  return self.bIsAlternateLightActive
end

function s_BW_IIUI_ToolSystem:OnAlternateLightActiveOpened()
  self.bIsAlternateLightActive = true
end

function s_BW_IIUI_ToolSystem:OnAlternateLightActiveClosed()
  self.bIsAlternateLightActive = false
end

function s_BW_IIUI_ToolSystem:RegisterAlternateLightOpenBroadcast(luaObject, callback, ...)
  if not self.CaseInspectModule then
    return
  end
  return self.CaseInspectModule:RegisterAlternateLightOpenBroadcast(luaObject, callback, ...)
end

function s_BW_IIUI_ToolSystem:UnregisterAlternateLightOpenBroadcast(bindID)
  if not self.CaseInspectModule then
    return
  end
  return self.CaseInspectModule:UnregisterAlternateLightOpenBroadcast(bindID)
end

function s_BW_IIUI_ToolSystem:RegisterAlternateLightCloseBroadcast(luaObject, callback, ...)
  if not self.CaseInspectModule then
    return
  end
  return self.CaseInspectModule:RegisterAlternateLightCloseBroadcast(luaObject, callback, ...)
end

function s_BW_IIUI_ToolSystem:UnregisterAlternateLightCloseBroadcast(bindID)
  if not self.CaseInspectModule then
    return
  end
  return self.CaseInspectModule:UnregisterAlternateLightCloseBroadcast(bindID)
end

function s_BW_IIUI_ToolSystem:OnFastCoreTIck(DeltaTime)
  if 1 == self.CurInputDevice then
    local Pos = UE.UWidgetLayoutLibrary.GetMousePositionOnViewport(_SP.GetWorld())
    local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
    if ViewportScale > 0 then
      Pos = UE.FVector2D(Pos.X * ViewportScale, Pos.Y * ViewportScale)
      self.CaseInspectModule:UpdateAlternateLightAimByScreenPosition(Pos)
    end
  elseif 2 == self.CurInputDevice then
    if self.CrosshairPanel_Lua then
      local Pos = self.CrosshairPanel_Lua:GetCrosshairViewportPixelPosition()
      if nil ~= Pos then
        self.CaseInspectModule:UpdateAlternateLightAimByScreenPosition(Pos)
      end
    end
  elseif 3 == self.CurInputDevice and self.CrosshairPanel_Lua then
    local Pos = self.CrosshairPanel_Lua:GetToolCrosshairAbsolutePos()
    if nil ~= Pos then
      self.CaseInspectModule:UpdateAlternateLightAimByScreenPosition(Pos)
    end
  end
end

function s_BW_IIUI_ToolSystem:RegisterFastCorTick()
  self:UnRegisterFastCoreTick()
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTIck)
end

function s_BW_IIUI_ToolSystem:UnRegisterFastCoreTick()
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
end

function s_BW_IIUI_ToolSystem:OnInputDeviceChanged(InputDevice)
  self.CurInputDevice = InputDevice
end

return s_BW_IIUI_ToolSystem
