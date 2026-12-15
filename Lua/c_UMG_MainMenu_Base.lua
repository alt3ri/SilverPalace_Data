local c_UMG_MainMenu_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainMenu_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PlayerName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Level = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NowExp = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaxExp = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WorldLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Exp = _SP.CommonDefine.WidgetLuaBindingType.float,
    Visibility_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Top_2 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Top_3 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Top_4 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Top_5 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Top_6 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BigWorldTime = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WorldLevelTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Visibility_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Name_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SText_GetAwayFromStack = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_GetAwayFromStack_Hover = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LevelMaxVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Top_1 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Visibility_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Name_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Visibility_Lock_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Opac_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_6 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Visibility_Top_Focus_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Focus_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Focus_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Focus_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Focus_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Img_Focus = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Protagonist_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MainMenu_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MainMenu_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:OnShow Please override this function on Controller")
end

function c_UMG_MainMenu_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Left_1_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Left_1_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Left_2_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Left_2_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Left_3_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Left_3_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Left_4_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Left_4_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Left_5_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Left_5_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Left_6_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Left_6_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Left_7_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Left_7_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Left_8_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Left_8_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Left_9_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Left_9_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_1_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_1_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_2_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_2_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_3_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_3_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_4_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_4_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_5_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_5_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_6_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_6_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_7_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_7_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_8_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_8_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Close_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnHovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnHovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnHovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnHovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnHovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnHovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnHovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnHovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnHovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnHovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnUnhovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnUnhovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnUnhovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnUnhovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnUnhovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnPressed Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnPressed Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnPressed Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnPressed Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnPressed Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnReleased()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_1_OnReleased Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnReleased()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_2_OnReleased Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnReleased()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_3_OnReleased Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnReleased()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_4_OnReleased Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnReleased()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_5_OnReleased Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_9_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_9_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_GetAwayFromStack_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_GetAwayFromStack_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnHovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnHovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnUnhovered Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnReleased()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnReleased Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Right_10_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Right_10_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Explain_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Explain_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MainMenu_Base:BindEvent_Button_Top_6_OnPressed Please override this function on Controller")
end

return c_UMG_MainMenu_Base
