local c_UMG_GFP_Popiuo_ItemBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GFP_Popiuo_ItemBase:SetShowData(...)
end

function c_UMG_GFP_Popiuo_ItemBase:InterfaceDisplay()
end

function c_UMG_GFP_Popiuo_ItemBase:CloseFloatingWindow()
  local GlobalFloatingPrompt = self:GetOtherSubModule("GlobalFloatingPrompt")
  if GlobalFloatingPrompt then
    GlobalFloatingPrompt:CloseFloatingWindow()
  end
end

return c_UMG_GFP_Popiuo_ItemBase
