local c_UMG_NewsPaper_History_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NewsPaper_History_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_History_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_NewsPaper_History_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_NewsPaper_History_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_History_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_NewsPaper_History_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_History_Base:OnShow Please override this function on Controller")
end

function c_UMG_NewsPaper_History_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_History_Base:OnHidden Please override this function on Controller")
end

function c_UMG_NewsPaper_History_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_History_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_NewsPaper_History_Base
