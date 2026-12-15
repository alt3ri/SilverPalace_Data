local c_UMG_TaskDisplay_area_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TaskDisplay_area_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Task_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_TextBlock_TaskTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_QuestMain_SizeBox_Operation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_RichText_Operation_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_QuestMain_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_POI_TextBlock_TaskTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_POI_SizeBox_Operation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_POI_RichText_Operation_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_POI_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Task_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_QuestMain_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_POI_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_POI_ImageProgressBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_POI_OverlayKeyPressTemp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_ImageArrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_OverlayKeyPressTemp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_ImageProgressBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_POI_ImageArrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_TaskDisplay_area_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_TaskDisplay_area_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_TaskDisplay_area_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_TaskDisplay_area_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_TaskDisplay_area_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_TaskDisplay_area_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_TaskDisplay_area_New_Base:OnHidden Please override this function on Controller")
end

function c_UMG_TaskDisplay_area_New_Base:BindEvent_Task_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_TaskDisplay_area_New_Base:BindEvent_Task_Button_OnClicked Please override this function on Controller")
end

function c_UMG_TaskDisplay_area_New_Base:BindEvent_Task_QuestMain_Button_Operation_OnClicked()
  _SP.Logger.LogWarn("c_UMG_TaskDisplay_area_New_Base:BindEvent_Task_QuestMain_Button_Operation_OnClicked Please override this function on Controller")
end

function c_UMG_TaskDisplay_area_New_Base:BindEvent_Task_POI_Button_Operation_OnClicked()
  _SP.Logger.LogWarn("c_UMG_TaskDisplay_area_New_Base:BindEvent_Task_POI_Button_Operation_OnClicked Please override this function on Controller")
end

return c_UMG_TaskDisplay_area_New_Base
