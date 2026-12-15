local c_UMG_AffinityUI_Memoir_Item_Detail_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Memoir_Item_Detail_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Toggle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Toggle_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_Memoir_Item_Detail_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_Memoir_Item_Detail_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_Memoir_Item_Detail_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AffinityUI_Memoir_Item_Detail_Base:BindEvent_Btn_Toggle_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail_Base:BindEvent_Btn_Toggle_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_AffinityUI_Memoir_Item_Detail_Base
