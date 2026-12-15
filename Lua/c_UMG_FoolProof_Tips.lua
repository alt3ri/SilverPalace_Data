local c_UMG_FoolProof_Tips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FoolProof_Tips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_FoolProof_Tips:OnUnInitialize()
end

function c_UMG_FoolProof_Tips:OnShow()
end

function c_UMG_FoolProof_Tips:OnHidden()
end

return c_UMG_FoolProof_Tips
