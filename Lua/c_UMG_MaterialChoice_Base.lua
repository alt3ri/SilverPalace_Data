local c_UMG_MaterialChoice_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MaterialChoice_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTxt_Materials_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Materials_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_SelectedMaterials_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:OnShow Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:BindEvent_Btn_BlankSpace_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:BindEvent_Btn_BlankSpace_OnClicked Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:BindEvent_Btn_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:BindEvent_Btn_Confirm_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:BindEvent_UMG_Common_Btn_New_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:BindEvent_UMG_Common_Btn_New_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:BindEvent_List_Materials_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:BindEvent_List_Materials_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:BindEvent_List_Materials_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:BindEvent_List_Materials_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:BindEvent_List_SelectedMaterials_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:BindEvent_List_SelectedMaterials_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_MaterialChoice_Base:BindEvent_List_SelectedMaterials_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_MaterialChoice_Base:BindEvent_List_SelectedMaterials_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_MaterialChoice_Base
