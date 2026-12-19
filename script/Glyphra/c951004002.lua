--Glyphra Nadir
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	Glyphra.AddLinkProcedure(c,1)
	Glyphra.AddSummonTrigger(c,id,CATEGORY_SPECIAL_SUMMON,s.target,s.operation,true)
	Glyphra.AddMaterialPlacement(c,id)
end
s.listed_series={Glyphra.SET}
function s.filter(c,e,tp,zone)
	return Glyphra.IsMonsterCard(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local zone=e:GetHandler():GetLinkedZone(tp)&ZONES_MMZ
	if chk==0 then return zone~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND,0,1,nil,e,tp,zone) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.operation(e,tp)
	local c=e:GetHandler()
	if not (c:IsRelateToEffect(e) and c:IsControler(tp) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE)) then return end
	local zone=c:GetLinkedZone(tp)&ZONES_MMZ
	if zone==0 or Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_HAND,0,1,1,nil,e,tp,zone)
	if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP,zone) end
end
