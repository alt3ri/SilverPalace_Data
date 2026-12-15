local ErrorCollectSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function ErrorCollectSystem:OnInitialize()
  self.profileName = "g_ErrorCollectSystem"
  self.Delegate_OnErrorExecute = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function ErrorCollectSystem:OnUnInitialize()
  self.Delegate_OnErrorExecute:RemoveAll()
end

return ErrorCollectSystem
