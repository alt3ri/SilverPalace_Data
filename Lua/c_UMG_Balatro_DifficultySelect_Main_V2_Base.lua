local c_UMG_Balatro_DifficultySelect_Main_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Panel_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Role_Name_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Role_Name_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Role_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Battle_Txt_Num_01_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Battle_Img_Item_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select4_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select4_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Select4_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select4_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select3_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select3_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Select3_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select3_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select2_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select2_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Select2_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select2_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Battle_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Battle_Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Battle_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select1_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select1_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Select1_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select1_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Battle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select0_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select0_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Trade_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select0_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select0_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Page_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Page_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_DifficultySelect_Btn_Text_Difficulty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Panel_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_DifficultySelect_Btn_Text_Name_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_DifficultySelect_Btn_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Role_Name_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select4_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select4_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select4_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select3_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select3_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select3_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select2_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select2_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select2_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Battle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select1_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select1_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select1_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select0_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select0_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Trade_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select0_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select0_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select0_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Page_L_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Page_R_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Img_Select_Care_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Balatro_DifficultySelect_Btn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Overlay_Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_DifficultySelect_Btn_Img_Lock_Card_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Balatro_DifficultySelect_Btn_Text_Nightmare_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Page_L_Key_Console_Keyboard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Page_L_Key_Console_Keyboard_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Page_R_Key_Console_Keyboard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Page_R_Key_Console_Keyboard_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Img_Complete_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select0_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select0_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select1_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select1_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select2_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select2_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select3_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select3_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select4_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Select4_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Balatro_DifficultySelect_Btn_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Balatro_DifficultySelect_Btn_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Page_R_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Page_R_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Page_R_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Page_R_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Page_L_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Page_L_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Page_L_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Balatro_DifficultySelect_Main_V2_Base:BindEvent_UMG_Page_L_Btn_ClickArea_OnPressed Please override this function on Controller")
end

return c_UMG_Balatro_DifficultySelect_Main_V2_Base
