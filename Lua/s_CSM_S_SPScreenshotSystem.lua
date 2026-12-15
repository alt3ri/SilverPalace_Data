local s_CSM_S_SPScreenshotSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_S_SPScreenshotSystem:OnConstruct(waiting_list)
  local game_system_manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil ~= game_system_manager then
    self.cpp_screenshot_system = game_system_manager:GetGameSystem(UE.USPScreenshotSystem.StaticClass())
  end
  self.capture_completed_event_id = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScreenshotCaptureCompleted, self, self.OnScreenshotCaptureCompleted)
  self.save_completed_event_id = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScreenshotSaveCompleted, self, self.OnScreenshotSaveCompleted)
end

function s_CSM_S_SPScreenshotSystem:OnInitialize(waiting_list)
end

function s_CSM_S_SPScreenshotSystem:OnInitializeNetworkData(waiting_list)
end

function s_CSM_S_SPScreenshotSystem:OnActive()
end

function s_CSM_S_SPScreenshotSystem:OnClear(waiting_list)
end

function s_CSM_S_SPScreenshotSystem:OnUnInitialize()
  if self.capture_completed_event_id ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.capture_completed_event_id)
    self.capture_completed_event_id = nil
  end
  if nil ~= self.save_completed_event_id then
    _SP.CppEventCenter:UnRegisterCppEvent(self.save_completed_event_id)
    self.save_completed_event_id = nil
  end
  if nil ~= self.active_capture_delegate then
    self.active_capture_delegate:UnBind()
    self.active_capture_delegate = nil
  end
  if nil ~= self.active_save_delegate then
    self.active_save_delegate:UnBind()
    self.active_save_delegate = nil
  end
  self.active_capture_handle_id = nil
  self.active_capture_source = nil
  self.active_save_handle_id = nil
  self.cpp_screenshot_system = nil
end

function s_CSM_S_SPScreenshotSystem:CaptureFullScreen(capture_source, request_source, lua_object, callback, ...)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPScreenshotSystem:CaptureFullScreen] capture_source=%s, source=%s", tostring(capture_source), tostring(request_source))
  if self.cpp_screenshot_system == nil then
    _SP.Logger.LogWarn("s_CSM_S_SPScreenshotSystem:CaptureFullScreen: USPScreenshotSystem not found !")
    return UE.ESPScreenshotErrorCode.ResourceUnavailable, 0
  end
  if nil ~= self.active_capture_delegate then
    _SP.Logger.LogWarn("[s_CSM_S_SPScreenshotSystem:CaptureFullScreen] Capture request rejected: active_source=%s, requested_source=%s", tostring(self.active_capture_source), tostring(request_source))
    return UE.ESPScreenshotErrorCode.OperationInProgress, 0
  end
  local request_delegate = _SP.DeclarationUtil.LuaDelegate()
  request_delegate:Bind(lua_object, callback, ...)
  if not request_delegate:IsBinded() then
    return UE.ESPScreenshotErrorCode.InvalidArgument, 0
  end
  self.active_capture_delegate = request_delegate
  self.active_capture_handle_id = 0
  self.active_capture_source = request_source
  local error_code, handle_id = self.cpp_screenshot_system:CaptureFullScreen(capture_source)
  if error_code ~= UE.ESPScreenshotErrorCode.Success or nil == handle_id or handle_id <= 0 then
    self.active_capture_delegate = nil
    self.active_capture_handle_id = nil
    self.active_capture_source = nil
    request_delegate:UnBind()
    if error_code == UE.ESPScreenshotErrorCode.OperationInProgress then
      _SP.Logger.LogWarn("[s_CSM_S_SPScreenshotSystem:CaptureFullScreen] Native capture request rejected: requested_source=%s", tostring(request_source))
    end
    return error_code, 0
  end
  if capture_source == UE.ESPScreenshotType.SlateWindow then
    self.active_capture_delegate = nil
    self.active_capture_handle_id = nil
    self.active_capture_source = nil
    request_delegate:Execute(handle_id, error_code)
    request_delegate:UnBind()
  else
    self.active_capture_handle_id = handle_id
  end
  return error_code, handle_id
end

function s_CSM_S_SPScreenshotSystem:SaveScreenshot(handle_id, category, lua_object, callback, ...)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPScreenshotSystem:SaveScreenshot] handle_id=%s, category=%s", tostring(handle_id), tostring(category or "Screenshot"))
  if self.cpp_screenshot_system == nil then
    return UE.ESPScreenshotErrorCode.ResourceUnavailable
  end
  if nil ~= self.active_save_delegate then
    return UE.ESPScreenshotErrorCode.OperationInProgress
  end
  local request_delegate = _SP.DeclarationUtil.LuaDelegate()
  request_delegate:Bind(lua_object, callback, ...)
  if not request_delegate:IsBinded() then
    return UE.ESPScreenshotErrorCode.InvalidArgument
  end
  self.active_save_delegate = request_delegate
  self.active_save_handle_id = handle_id
  local error_code = self.cpp_screenshot_system:SaveScreenshot(handle_id, category or "Screenshot")
  if error_code ~= UE.ESPScreenshotErrorCode.Success then
    self.active_save_delegate = nil
    self.active_save_handle_id = nil
    request_delegate:UnBind()
  end
  return error_code
end

function s_CSM_S_SPScreenshotSystem:GetScreenshotTexture(handle_id)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPScreenshotSystem:GetScreenshotTexture] handle_id=%s", tostring(handle_id))
  if self.cpp_screenshot_system == nil then
    return nil
  end
  return self.cpp_screenshot_system:GetScreenshotTexture(handle_id)
end

function s_CSM_S_SPScreenshotSystem:GetSavedDirectory(category)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPScreenshotSystem:GetSavedDirectory] category=%s", tostring(category or "Screenshot"))
  if self.cpp_screenshot_system == nil then
    return ""
  end
  return self.cpp_screenshot_system:GetSavedDirectory(category or "Screenshot")
end

function s_CSM_S_SPScreenshotSystem:GetSavedFilePath(handle_id)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPScreenshotSystem:GetSavedFilePath] handle_id=%s", tostring(handle_id))
  if self.cpp_screenshot_system == nil then
    return ""
  end
  return self.cpp_screenshot_system:GetSavedFilePath(handle_id)
end

function s_CSM_S_SPScreenshotSystem:ReleaseScreenshot(handle_id)
  _SP.Logger.LogWithGFrameNumber("[s_CSM_S_SPScreenshotSystem:ReleaseScreenshot] handle_id=%s", tostring(handle_id))
  if self.cpp_screenshot_system ~= nil then
    self.cpp_screenshot_system:ReleaseScreenshot(handle_id)
  end
end

function s_CSM_S_SPScreenshotSystem:OnScreenshotCaptureCompleted(error_code)
  local request_delegate = self.active_capture_delegate
  local handle_id = self.active_capture_handle_id
  self.active_capture_delegate = nil
  self.active_capture_handle_id = nil
  self.active_capture_source = nil
  if nil ~= request_delegate then
    request_delegate:ExecuteIfBind(handle_id, error_code)
    request_delegate:UnBind()
  end
end

function s_CSM_S_SPScreenshotSystem:OnScreenshotSaveCompleted(error_code)
  local request_delegate = self.active_save_delegate
  local handle_id = self.active_save_handle_id
  self.active_save_delegate = nil
  self.active_save_handle_id = nil
  if nil ~= request_delegate then
    request_delegate:ExecuteIfBind(handle_id, error_code)
    request_delegate:UnBind()
  end
end

return s_CSM_S_SPScreenshotSystem
