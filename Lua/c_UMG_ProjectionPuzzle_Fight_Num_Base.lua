local c_UMG_ProjectionPuzzle_Fight_Num_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ProjectionPuzzle_Fight_Num_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Fight_Num_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ProjectionPuzzle_Fight_Num_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Fight_Num_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ProjectionPuzzle_Fight_Num_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Fight_Num_Base:OnShow Please override this function on Controller")
end

function c_UMG_ProjectionPuzzle_Fight_Num_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Fight_Num_Base:OnHidden Please override this function on Controller")
end

return c_UMG_ProjectionPuzzle_Fight_Num_Base
