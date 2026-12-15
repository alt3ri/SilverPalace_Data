local c_UMG_HorseRace_Settlement_Rank_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Settlement_Rank_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Player_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Player_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Rank_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HorseRace_Settlement_Rank_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Rank_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HorseRace_Settlement_Rank_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Rank_Base:OnShow Please override this function on Controller")
end

function c_UMG_HorseRace_Settlement_Rank_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Rank_Base:OnHidden Please override this function on Controller")
end

function c_UMG_HorseRace_Settlement_Rank_Base:BindEvent_List_Player_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Rank_Base:BindEvent_List_Player_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_HorseRace_Settlement_Rank_Base:BindEvent_List_Player_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Rank_Base:BindEvent_List_Player_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_HorseRace_Settlement_Rank_Base:BindEvent_List_Player_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Rank_Base:BindEvent_List_Player_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_HorseRace_Settlement_Rank_Base
