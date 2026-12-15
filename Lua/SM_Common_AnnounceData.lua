local SM_Common_AnnounceData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AnnounceData.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AnnounceData/SMC_Common_AnnounceData"):New()
SM_Common_AnnounceData.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AnnounceData/SL_Common_AnnounceData"):New()

function SM_Common_AnnounceData:OnConstruct(MainModuleConfig)
end

function SM_Common_AnnounceData:OnInitialize(MainModuleConfig)
end

function SM_Common_AnnounceData:OnUnInitialize()
end

function SM_Common_AnnounceData:NeedAutoTickSystem()
  return true
end

function SM_Common_AnnounceData:GetWidgetTable()
  return self:GetSubModuleSystem("NoticeSystem").WidgetTable
end

return SM_Common_AnnounceData
