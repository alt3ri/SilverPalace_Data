local SM_Common_StuckEscape = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_StuckEscape.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StuckEscape/SMC_Common_StuckEscape"):New()
SM_Common_StuckEscape.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StuckEscape/SL_Common_StuckEscape"):New()

function SM_Common_StuckEscape:OnConstruct(MainModuleConfig)
end

function SM_Common_StuckEscape:OnInitialize(MainModuleConfig)
end

function SM_Common_StuckEscape:OnUnInitialize()
end

function SM_Common_StuckEscape:BindStuckEscapeEndDelegate(luaobject, callback, ...)
  if self.SubSystems.StuckEscapeSystem then
    return self.SubSystems.StuckEscapeSystem:BindStuckEscapeEndDelegate(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_StuckEscape:UnBindStuckEscapeEndDelegate(bind_id)
  if self.SubSystems.StuckEscapeSystem then
    self.SubSystems.StuckEscapeSystem:UnBindStuckEscapeEndDelegate(bind_id)
  end
end

function SM_Common_StuckEscape:BindStuckEscapeBeginDelegate(luaobject, callback, ...)
  if self.SubSystems.StuckEscapeSystem then
    return self.SubSystems.StuckEscapeSystem:BindStuckEscapeBeginDelegate(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_StuckEscape:UnBindStuckEscapeBeginDelegate(bind_id)
  if self.SubSystems.StuckEscapeSystem then
    self.SubSystems.StuckEscapeSystem:UnBindStuckEscapeBeginDelegate(bind_id)
  end
end

function SM_Common_StuckEscape:OnStuckEscapeBegin()
  if self.SubSystems.StuckEscapeSystem then
    self.SubSystems.StuckEscapeSystem:OnStuckEscapeBegin()
  end
end

function SM_Common_StuckEscape:OnTravalMap()
  if self.SubSystems.StuckEscapeSystem then
    self.SubSystems.StuckEscapeSystem:OnTravalMap()
  end
end

function SM_Common_StuckEscape:SetSetStuckEscapeActive()
  if self.SubSystems.StuckEscapeSystem then
    self.SubSystems.StuckEscapeSystem:SetStuckEscapeActive()
  end
end

function SM_Common_StuckEscape:ClearStuckEscapeActive()
  if self.SubSystems.StuckEscapeSystem then
    self.SubSystems.StuckEscapeSystem:ClearStuckEscapeActive()
  end
end

function SM_Common_StuckEscape:GetStuckEscapeActive()
  if self.SubSystems.StuckEscapeSystem then
    return self.SubSystems.StuckEscapeSystem:GetStuckEscapeActive()
  end
end

return SM_Common_StuckEscape
