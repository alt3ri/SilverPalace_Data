local c_UMG_BattleTutorialInfo_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleTutorialInfo_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    EmptyPlaceHolder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_Main_Base:BindEvent_UMG_BattleTutorialInfo_MoveList_UniFallView_Move_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main_Base:BindEvent_UMG_BattleTutorialInfo_MoveList_UniFallView_Move_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_Main_Base:BindEvent_UMG_BattleTutorialInfo_MoveList_UniFallView_Move_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main_Base:BindEvent_UMG_BattleTutorialInfo_MoveList_UniFallView_Move_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_Main_Base:BindEvent_UMG_BattleTutorialInfo_MoveList_UniFallView_Move_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main_Base:BindEvent_UMG_BattleTutorialInfo_MoveList_UniFallView_Move_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_BattleTutorialInfo_Main_Base
