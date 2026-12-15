local c_UMG_AssassinationMark = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_AssassinationMark:OnInitialize()
end

function c_UMG_AssassinationMark:OnUnInitialize()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_AssassinationMark:OnCoreTick(DeltaTime)
end

return c_UMG_AssassinationMark
