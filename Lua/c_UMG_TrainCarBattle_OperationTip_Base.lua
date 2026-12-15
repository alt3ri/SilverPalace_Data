local c_UMG_TrainCarBattle_OperationTip_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TrainCarBattle_OperationTip_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Shoot_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Aim_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_OperationTip_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_TrainCarBattle_OperationTip_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_OperationTip_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_TrainCarBattle_OperationTip_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_OperationTip_Base:OnShow Please override this function on Controller")
end

function c_UMG_TrainCarBattle_OperationTip_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_OperationTip_Base:OnHidden Please override this function on Controller")
end

return c_UMG_TrainCarBattle_OperationTip_Base
