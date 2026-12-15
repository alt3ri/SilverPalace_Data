local c_UMG_GachaUI_ResultList_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_ResultList_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_ItemValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GachaUI_ResultList_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GachaUI_ResultList_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_GachaUI_ResultList_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GachaUI_ResultList_New_Base:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New_Base:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_GachaUI_ResultList_New_Base:BindEvent_Btn_BgClose_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultList_New_Base:BindEvent_Btn_BgClose_OnClicked Please override this function on Controller")
end

return c_UMG_GachaUI_ResultList_New_Base
