local SM_Common_Screenshot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Screenshot.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Screenshot/SMC_Common_Screenshot"):New()
SM_Common_Screenshot.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Screenshot/SL_Common_Screenshot"):New()

function SM_Common_Screenshot:OnConstruct(main_module_config)
  self._screenshot_system = self:GetSubModuleSystem("SPScreenshotSystem")
end

function SM_Common_Screenshot:OnInitialize(main_module_config)
end

function SM_Common_Screenshot:OnUnInitialize()
  self._screenshot_system = nil
end

function SM_Common_Screenshot:CaptureFullScreen(capture_source, request_source, lua_object, callback, ...)
  return self._screenshot_system:CaptureFullScreen(capture_source, request_source, lua_object, callback, ...)
end

function SM_Common_Screenshot:SaveScreenshot(handle_id, category, lua_object, callback, ...)
  return self._screenshot_system:SaveScreenshot(handle_id, category, lua_object, callback, ...)
end

function SM_Common_Screenshot:GetScreenshotTexture(handle_id)
  return self._screenshot_system:GetScreenshotTexture(handle_id)
end

function SM_Common_Screenshot:GetSavedDirectory(category)
  return self._screenshot_system:GetSavedDirectory(category)
end

function SM_Common_Screenshot:GetSavedFilePath(handle_id)
  return self._screenshot_system:GetSavedFilePath(handle_id)
end

function SM_Common_Screenshot:ReleaseScreenshot(handle_id)
  self._screenshot_system:ReleaseScreenshot(handle_id)
end

return SM_Common_Screenshot
