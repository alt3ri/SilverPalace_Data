local c_UMG_BattleTutorialInfo_MoveList_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleTutorialInfo_MoveList_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_RoleIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_RoleIcon_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_RoleIcon_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_RoleIcon_1_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_MoveList_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_MoveList_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList_Base:OnShow Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_MoveList_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_MoveList_Base:BindEvent_UniFallView_Move_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList_Base:BindEvent_UniFallView_Move_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_MoveList_Base:BindEvent_UniFallView_Move_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList_Base:BindEvent_UniFallView_Move_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_MoveList_Base:BindEvent_UniFallView_Move_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList_Base:BindEvent_UniFallView_Move_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_BattleTutorialInfo_MoveList_Base
