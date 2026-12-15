local c_UMG_ProjectionPuzzle_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ProjectionPuzzle_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Settlement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LevelName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_NewRecord_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Primary_Dark_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Btn_Next_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Primary_Light_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ProjectionPuzzle_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ProjectionPuzzle_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_ProjectionPuzzle_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ProjectionPuzzle_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ProjectionPuzzle_Main_Base:BindEvent_UMG_Common_Btn_Primary_Dark_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Main_Base:BindEvent_UMG_Common_Btn_Primary_Dark_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ProjectionPuzzle_Main_Base:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ProjectionPuzzle_Main_Base:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_ProjectionPuzzle_Main_Base
