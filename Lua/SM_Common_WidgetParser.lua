local SM_Common_WidgetParser = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WidgetParser.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WidgetParser/SMC_Common_WidgetParser"):New()
SM_Common_WidgetParser.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WidgetParser/SL_Common_WidgetParser"):New()

function SM_Common_WidgetParser:OnConstruct(MainModuleConfig)
end

function SM_Common_WidgetParser:OnInitialize(MainModuleConfig)
end

function SM_Common_WidgetParser:OnUnInitialize()
end

function SM_Common_WidgetParser:ParseContentBox(TabTable, PanelBaseData)
  return self:GetSubModuleSystem("WidgetParserSystem"):GenerateContent(TabTable, PanelBaseData)
end

return SM_Common_WidgetParser
