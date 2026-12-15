local c_UMG_Chat_InitiateMain_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Chat_InitiateMain_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Friend_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_Search_Text_Search_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_Search_Horizontal_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Chat_InitiateMain_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Chat_InitiateMain_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Chat_InitiateMain_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Chat_InitiateMain_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Chat_InitiateMain_Base:OnShow Please override this function on Controller")
end

function c_UMG_Chat_InitiateMain_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Chat_InitiateMain_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Chat_InitiateMain_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Chat_InitiateMain_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Chat_InitiateMain_Base:BindEvent_UMG_Friend_Search_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Chat_InitiateMain_Base:BindEvent_UMG_Friend_Search_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Chat_InitiateMain_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Chat_InitiateMain_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Chat_InitiateMain_Base:BindEvent_UniFallView_List_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Chat_InitiateMain_Base:BindEvent_UniFallView_List_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_Chat_InitiateMain_Base
