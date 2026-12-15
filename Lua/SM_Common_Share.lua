local SM_Common_Share = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Share.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Share/SMC_Common_Share"):New()
SM_Common_Share.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Share/SL_Common_Share"):New()

function SM_Common_Share:OnConstruct(main_module_config)
  self._share_system = self:GetSubModuleSystem("SPShareSystem")
end

function SM_Common_Share:OnInitialize(main_module_config)
end

function SM_Common_Share:OnUnInitialize()
  self._share_system = nil
end

function SM_Common_Share:ShareScreenshot(screenshot_handle_id, channel)
  return self._share_system:ShareScreenshot(screenshot_handle_id, channel)
end

function SM_Common_Share:ShareImage(image_path, channel)
  return self._share_system:ShareImage(image_path, channel)
end

function SM_Common_Share:GetShareChannelConfig(channel, try)
  return self._share_system:GetShareChannelConfig(channel, try)
end

function SM_Common_Share:GetShareChannelList(out_share_channel_list)
  return self._share_system:GetShareChannelList(out_share_channel_list)
end

return SM_Common_Share
