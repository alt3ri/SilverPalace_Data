local c_UMG_Common_Tab_Primary_Moblie_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Tab_Primary_Moblie_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.LogWarn("c_UMG_Common_Tab_Primary_Moblie_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Tab_Primary_Moblie_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Tab_Primary_Moblie_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Tab_Primary_Moblie_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Tab_Primary_Moblie_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Tab_Primary_Moblie_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Tab_Primary_Moblie_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Tab_Primary_Moblie_Base:BindEvent_List_Tab_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Common_Tab_Primary_Moblie_Base:BindEvent_List_Tab_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Common_Tab_Primary_Moblie_Base:BindEvent_List_Tab_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Common_Tab_Primary_Moblie_Base:BindEvent_List_Tab_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_Common_Tab_Primary_Moblie_Base
