local c_UMG_AffinityUI_AwardList_Item_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_AwardList_Item_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UniFallView_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_AwardList_Item_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_AwardList_Item_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_AwardList_Item_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AffinityUI_AwardList_Item_V2_Base:BindEvent_UniFallView_Reward_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2_Base:BindEvent_UniFallView_Reward_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_AffinityUI_AwardList_Item_V2_Base:BindEvent_UniFallView_Reward_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2_Base:BindEvent_UniFallView_Reward_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_AffinityUI_AwardList_Item_V2_Base:BindEvent_UniFallView_Reward_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2_Base:BindEvent_UniFallView_Reward_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_AffinityUI_AwardList_Item_V2_Base
