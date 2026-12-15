local c_UMG_Lockpick_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Lockpick_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Btn_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Nomal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Gold_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_UMG_Lockpick_Lock_State_Img_Lock_Purple_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DragSurface_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LockNumber_UMG_Lockpick_Lock_State_MI_UIFX_UMG_Lockpick_Lock_State_Process_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Lockpick_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Lockpick_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Lockpick_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Lockpick_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Lockpick_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Lockpick_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Lockpick_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Lockpick_Main_Base:BindEvent_InputPrompt_List_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Lockpick_Main_Base:BindEvent_InputPrompt_List_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Lockpick_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Lockpick_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Lockpick_Main_Base
