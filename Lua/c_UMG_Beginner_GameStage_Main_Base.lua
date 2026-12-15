local c_UMG_Beginner_GameStage_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Beginner_GameStage_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Stage_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Stage_Pro_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Finish_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Stage_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Stage_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Stage_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:BindEvent_Btn_Left_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:BindEvent_Btn_Left_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:BindEvent_Btn_Right_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:BindEvent_Btn_Right_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:BindEvent_Btn_Claim_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:BindEvent_Btn_Claim_OnClicked Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:BindEvent_List_Item_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:BindEvent_List_Item_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:BindEvent_StageOpenRewardPopup_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:BindEvent_StageOpenRewardPopup_OnClicked Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:BindEvent_List_Item_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:BindEvent_List_Item_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:BindEvent_List_Stage_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:BindEvent_List_Stage_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Beginner_GameStage_Main_Base:BindEvent_List_Stage_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main_Base:BindEvent_List_Stage_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_Beginner_GameStage_Main_Base
