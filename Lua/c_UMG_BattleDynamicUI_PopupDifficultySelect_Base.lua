local c_UMG_BattleDynamicUI_PopupDifficultySelect_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_FilterList_Cell_4_Text_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_FilterList_Cell_3_Text_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_FilterList_Cell_2_Text_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_FilterList_Cell_1_Text_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:OnShow Please override this function on Controller")
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_PopupDifficultySelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BattleDynamicUI_PopupDifficultySelect_Base
