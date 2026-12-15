local s_CSM_SFC_SystemFunctionTypeDecoder = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SFC_SystemFunctionTypeDecoder:OnConstruct(waitingList)
  _SP.SystemFunctionController:InitConfigData()
  self.FunctionTypeMap = _SP.SystemFunctionController.Config.SystemFunctionType
end

function s_CSM_SFC_SystemFunctionTypeDecoder:GetAllFunctionType()
  local RetArr = _SP.DeclarationUtil.LuaArray()
  for k, v in pairs(self.FunctionTypeMap) do
    RetArr:Add(v)
  end
  return RetArr
end

return s_CSM_SFC_SystemFunctionTypeDecoder
