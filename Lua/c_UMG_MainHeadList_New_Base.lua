local c_UMG_MainHeadList_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainHeadList_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HeadListItem04_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_TextBlock_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HeadListItem01_TextBlock_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_ProgressBar_Skill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem01_ProgressBar_Skill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HeadListItem01_Image_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem01_HealthBarRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Overlay_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem03_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_TextBlock_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HeadListItem02_TextBlock_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_ProgressBar_Skill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_ProgressBar_Skill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HeadListItem02_Image_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_HealthBarRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_ProgressBar_Skill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Overlay_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_TextBlock_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HeadListItem03_TextBlock_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_ProgressBar_Skill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HeadListItem03_Image_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem03_HealthBarRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Overlay_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem01_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_TextBlock_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HeadListItem04_TextBlock_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_ProgressBar_Skill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem04_ProgressBar_Skill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HeadListItem04_Image_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem04_HealthBarRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Overlay_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_Change_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem01_Image_ShadowRole_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_ShadowSkill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_ShadowBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_Image_ShadowInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_ShadowRole_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_ShadowSkill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_ShadowBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_ShadowInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_ShadowRole_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_ShadowSkill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_ShadowBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_ShadowInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_ShadowRole_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_ShadowSkill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_ShadowBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem04_Image_ShadowInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem01_WidgetSwitcher_Head_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HeadListItem02_WidgetSwitcher_Head_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HeadListItem03_WidgetSwitcher_Head_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HeadListItem04_WidgetSwitcher_Head_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_MainHeadList_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MainHeadList_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MainHeadList_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MainHeadList_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MainHeadList_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_MainHeadList_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MainHeadList_New_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MainHeadList_New_Base:BindEvent_HeadListItem04_Button_HeadItem_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainHeadList_New_Base:BindEvent_HeadListItem04_Button_HeadItem_OnClicked Please override this function on Controller")
end

function c_UMG_MainHeadList_New_Base:BindEvent_HeadListItem03_Button_HeadItem_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainHeadList_New_Base:BindEvent_HeadListItem03_Button_HeadItem_OnClicked Please override this function on Controller")
end

function c_UMG_MainHeadList_New_Base:BindEvent_HeadListItem02_Button_HeadItem_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainHeadList_New_Base:BindEvent_HeadListItem02_Button_HeadItem_OnClicked Please override this function on Controller")
end

function c_UMG_MainHeadList_New_Base:BindEvent_HeadListItem01_Button_HeadItem_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainHeadList_New_Base:BindEvent_HeadListItem01_Button_HeadItem_OnClicked Please override this function on Controller")
end

return c_UMG_MainHeadList_New_Base
