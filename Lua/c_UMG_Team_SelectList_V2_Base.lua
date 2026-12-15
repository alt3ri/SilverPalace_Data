local c_UMG_Team_SelectList_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_SelectList_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamSelect_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamSelect_NoSelectTip_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamSelect_NoSelectTip_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Team_NameBoard_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Team_NameBoard_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Role_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Filter_Menu_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Team_SelectList_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Team_SelectList_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Team_SelectList_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Team_SelectList_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Team_SelectList_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Team_SelectList_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Team_SelectList_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Team_SelectList_V2_Base:BindEvent_Filter_Group_WBP_Common_Filter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_SelectList_V2_Base:BindEvent_Filter_Group_WBP_Common_Filter_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Team_SelectList_V2_Base:BindEvent_Filter_Group_WBP_Common_Sort_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_SelectList_V2_Base:BindEvent_Filter_Group_WBP_Common_Sort_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Team_SelectList_V2_Base:BindEvent_Filter_Group_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_SelectList_V2_Base:BindEvent_Filter_Group_WBP_Common_Reverse_Cell_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Team_SelectList_V2_Base
