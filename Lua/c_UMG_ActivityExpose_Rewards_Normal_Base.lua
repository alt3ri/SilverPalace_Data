local c_UMG_ActivityExpose_Rewards_Normal_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityExpose_Rewards_Normal_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Normal_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ActivityExpose_Rewards_Normal_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Normal_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ActivityExpose_Rewards_Normal_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Normal_Base:OnShow Please override this function on Controller")
end

function c_UMG_ActivityExpose_Rewards_Normal_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Normal_Base:OnHidden Please override this function on Controller")
end

return c_UMG_ActivityExpose_Rewards_Normal_Base
