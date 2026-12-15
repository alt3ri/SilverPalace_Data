local c_UMG_Hunt_Progress_Feedback_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Hunt_Progress_Feedback_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tilte_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slider_Particle_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_1_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Glow_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Particle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Hunt_Progress_Feedback_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Hunt_Progress_Feedback_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Hunt_Progress_Feedback_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Hunt_Progress_Feedback_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Hunt_Progress_Feedback_Base:OnShow Please override this function on Controller")
end

function c_UMG_Hunt_Progress_Feedback_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Hunt_Progress_Feedback_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Hunt_Progress_Feedback_Base
