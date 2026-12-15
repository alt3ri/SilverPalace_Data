local c_UMG_ProjectionPuzzle_Fight_Num = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ProjectionPuzzle_Fight_Num:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_ProjectionPuzzle_Fight_Num:OnUnInitialize()
end

function c_UMG_ProjectionPuzzle_Fight_Num:OnShow()
  _SP.Logger.Log("[c_UMG_ProjectionPuzzle_Fight_Num] OnShow")
end

function c_UMG_ProjectionPuzzle_Fight_Num:OnHidden()
end

function c_UMG_ProjectionPuzzle_Fight_Num:OnPercentChange(Percent)
  self.WidgetBinding.Text_Num_Text = tostring(Percent) .. "%"
end

return c_UMG_ProjectionPuzzle_Fight_Num
