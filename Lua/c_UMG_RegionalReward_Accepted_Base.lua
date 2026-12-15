local c_UMG_RegionalReward_Accepted_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RegionalReward_Accepted_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Annotation_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Map_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Map_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Map_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Overlay_Map_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_RegionalReward_Accepted_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RegionalReward_Accepted_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_Accepted_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RegionalReward_Accepted_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_Accepted_Base:OnShow Please override this function on Controller")
end

function c_UMG_RegionalReward_Accepted_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_Accepted_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RegionalReward_Accepted_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_Accepted_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RegionalReward_Accepted_Base:BindEvent_Btn_Map_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_Accepted_Base:BindEvent_Btn_Map_OnClicked Please override this function on Controller")
end

return c_UMG_RegionalReward_Accepted_Base
