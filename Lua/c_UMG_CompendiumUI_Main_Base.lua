local c_UMG_CompendiumUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CompendiumUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Equipment_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Equipment_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Information_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Information_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Book_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Book_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CompendiumUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CompendiumUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_CompendiumUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CompendiumUI_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CompendiumUI_Main_Base:BindEvent_Entrance_Equipment_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Main_Base:BindEvent_Entrance_Equipment_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_CompendiumUI_Main_Base:BindEvent_Entrance_Information_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Main_Base:BindEvent_Entrance_Information_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_CompendiumUI_Main_Base:BindEvent_Entrance_Book_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Main_Base:BindEvent_Entrance_Book_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_CompendiumUI_Main_Base:BindEvent_Btn_StayTuned_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Main_Base:BindEvent_Btn_StayTuned_OnClicked Please override this function on Controller")
end

return c_UMG_CompendiumUI_Main_Base
