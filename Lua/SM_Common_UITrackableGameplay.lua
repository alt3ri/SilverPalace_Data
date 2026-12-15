local SM_Common_UITrackableGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_UITrackableGameplay.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_UITrackableGameplay/SMC_Common_UITrackableGameplay"):New()
SM_Common_UITrackableGameplay.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_UITrackableGameplay/SL_Common_UITrackableGameplay"):New()

function SM_Common_UITrackableGameplay:OnInitialize(MainModuleConfig)
end

function SM_Common_UITrackableGameplay:OnUnInitialize()
end

return SM_Common_UITrackableGameplay
