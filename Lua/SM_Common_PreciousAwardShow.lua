local SM_Common_PreciousAwardShow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PreciousAwardShow.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PreciousAwardShow/SMC_Common_PreciousAwardShow"):New()
SM_Common_PreciousAwardShow.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PreciousAwardShow/SL_Common_PreciousAwardShow"):New()

function SM_Common_PreciousAwardShow:OnConstruct(MainModuleConfig)
end

function SM_Common_PreciousAwardShow:OnInitialize(MainModuleConfig)
end

function SM_Common_PreciousAwardShow:OnUnInitialize()
end

function SM_Common_PreciousAwardShow:EnqueueObtainRareItems(RareItemDataList, ItemSource)
  local Dispatcher = self:GetSubModuleSystem("Dispatcher")
  if nil ~= Dispatcher then
    Dispatcher:HandleObtainRareItems(RareItemDataList, ItemSource)
  else
    _SP.Logger.LogWarn("SM_Common_PreciousAwardShow:EnqueueObtainRareItems Dispatcher is nil")
  end
end

function SM_Common_PreciousAwardShow:RegisterShowDataDispatchDelegate(lua_object, callback, ...)
  local Dispatcher = self:GetSubModuleSystem("Dispatcher")
  return nil ~= Dispatcher and Dispatcher:RegisterShowDataDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PreciousAwardShow:UnRegisterShowDataDispatchDelegate(bind_id)
  local Dispatcher = self:GetSubModuleSystem("Dispatcher")
  if nil ~= Dispatcher then
    Dispatcher:UnRegisterShowDataDelegate(bind_id)
  end
end

return SM_Common_PreciousAwardShow
