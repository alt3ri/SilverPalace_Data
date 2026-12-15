local c_UMG_CharacterBuff_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterBuff_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_Ellipsis_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_BuffList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_SquareList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Ellipsis02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterBuff_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterBuff_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterBuff_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_BuffList_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_BuffList_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_BuffList_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_BuffList_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_BuffList_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_BuffList_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_SquareList_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_SquareList_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_SquareList_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_SquareList_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_SquareList_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2_Base:BindEvent_UniFallView_SquareList_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_CharacterBuff_V2_Base
