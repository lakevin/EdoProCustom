--Glyphra Scribe
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	Glyphra.AddSummonTrigger(c,id,CATEGORY_SEARCH|CATEGORY_TOHAND,
		Glyphra.SearchTarget(Glyphra.SpellToHand),Glyphra.SearchOperation(Glyphra.SpellToHand))
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,1))
	e:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e:SetType(EFFECT_TYPE_IGNITION)
	e:SetRange(LOCATION_MZONE)
	e:SetCountLimit(1,{id,1})
	e:SetCost(Cost.SelfTribute)
	e:SetTarget(s.sptarget)
	e:SetOperation(s.spoperation)
	c:RegisterEffect(e)
end
s.listed_series={Glyphra.SET}
function s.spfilter(c,e,tp)
	return Glyphra.IsMonsterCard(c) and not c:IsOriginalType(TYPE_EXTRA) and not c:IsCode(id)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptarget(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler())>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.spoperation(e,tp)
	Glyphra.ExtraDeckLock(e,tp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
