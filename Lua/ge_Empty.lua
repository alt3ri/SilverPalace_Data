local ge_Empty = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")

function ge_Empty:OnInitialize()
end

function ge_Empty:Subscribe(subscription_id, table_cfg)
end

function ge_Empty:UnSubscribe(subscription_id)
end

function ge_Empty:OnActivate()
  self.Super.Super.OnActivate(self)
end

function ge_Empty:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
end

function ge_Empty:Cleanup()
  self.Super.Super.Cleanup(self)
end

return ge_Empty
