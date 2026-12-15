local c_UMG_Activity_Common_CharacterInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Common_CharacterInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Property_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_View_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Activity_Common_CharacterInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Common_CharacterInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_CharacterInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Common_CharacterInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_CharacterInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_Activity_Common_CharacterInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_CharacterInfo_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Activity_Common_CharacterInfo_Base:BindEvent_Btn_View_Character_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_CharacterInfo_Base:BindEvent_Btn_View_Character_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Activity_Common_CharacterInfo_Base
