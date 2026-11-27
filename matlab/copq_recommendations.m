function rec = copq_recommendations(res, C)
%COPQ_RECOMMENDATIONS  Turn DEMATEL results into a focus / priority list.
%   rec = copq_recommendations(res) uses the output of dematel_analysis.
%   rec = copq_recommendations(res, C) also uses copq_causes() names.
%
%   Logic (follows Sections 2.7.3 and 2.9 of the report):
%     Tier 1  "Solve first"      Quadrant I  (core causes)   sorted by D-R
%     Tier 2  "Root driver"      Quadrant II (driving causes) sorted by D-R
%     Tier 3  "Watch"            Balanced factors (|D-R| < tol)
%     Tier 4  "Monitor as KPI"   Quadrant IV (core effects)   sorted by D+R
%     Tier 5  "Follows causes"   Quadrant III (independent effects) by D+R
%   Prevention spending goes to tiers 1-2; the indicators of tier 4 show
%   whether the prevention works.
%
%   rec is a 1 x n struct array (ordered by priority) with fields:
%     priority, idx, code, name, tier, tierName, D, R, P, E, quadrant,
%     drives (codes of the 3 factors it influences most, from T),
%     drivenBy (codes of the 3 factors that influence it most), actions

if nargin < 2, C = copq_causes(); end
n = res.n;

tierOf = zeros(n, 1);
tierOf(res.quadNum == 1) = 1;
tierOf(res.quadNum == 2) = 2;
tierOf(res.quadNum == 0) = 3;
tierOf(res.quadNum == 4) = 4;
tierOf(res.quadNum == 3) = 5;
tierNames = {'Solve first (core cause)', 'Root driver (driving cause)', ...
             'Watch (balanced)', 'Monitor as KPI (core effect)', ...
             'Follows the causes (independent effect)'};

% Secondary sort key inside each tier
key = zeros(n, 1);
for i = 1:n
    if tierOf(i) <= 3
        key(i) = res.E(i);
    else
        key(i) = res.P(i);
    end
end
% sort by tier ascending, then key descending
[~, order] = sortrows([tierOf, -key]);

actions = prevention_actions();
T = res.T;
rec = struct([]);
for p = 1:n
    i = order(p);
    row = T(i, :); row(i) = -Inf;
    [~, dOut] = sort(row, 'descend');
    col = T(:, i)'; col(i) = -Inf;
    [~, dIn] = sort(col, 'descend');
    rec(p).priority = p;
    rec(p).idx      = i;
    rec(p).code     = C.codes{i};
    rec(p).name     = C.names{i};
    rec(p).tier     = tierOf(i);
    rec(p).tierName = tierNames{tierOf(i)};
    rec(p).D        = res.D(i);
    rec(p).R        = res.R(i);
    rec(p).P        = res.P(i);
    rec(p).E        = res.E(i);
    rec(p).quadrant = res.quadrant{i};
    rec(p).drives   = C.codes(dOut(1:3));
    rec(p).drivenBy = C.codes(dIn(1:3));
    rec(p).actions  = actions.(C.codes{i});
end
end

function a = prevention_actions()
% Prevention actions. DT, PIT, IC, SB, ID, IR and ST come from Table 2.12
% of the report; the others are suggested actions for the case where a
% new data set turns them into net causes.
a.DT  = 'Planned preventive maintenance of critical equipment; critical spare-parts stock; maintenance management system with fault-diagnosis checklists; service-level agreements with response times.';
a.PIT = 'Maintenance management system with fault-diagnosis checklists; clear escalation paths; root-cause analysis routines; response-time service-level agreements.';
a.IC  = 'Standardized hand-offs (e.g. SBAR); electronic approvals for transfers and discharges; daily bed and theatre huddles; one coordination point for each patient pathway.';
a.SB  = 'Safe-staffing ratios; workload and overtime monitoring; retention and recognition programs; protected rest; structured onboarding for replacements.';
a.ID  = 'Structured electronic records with mandatory allergy and medication fields; pre-operative documentation checklists; documentation audits.';
a.IR  = 'Closed-loop result notification; barcode specimen labelling; result tracking and escalation of critical values.';
a.ST  = 'Training and super-users before go-live; phased implementation; parallel running and downtime procedures for new systems.';
a.CF  = 'Clinical pathways and protocols; peer review of failed treatments; outcome monitoring and early review of non-improving patients.';
a.OC  = 'Capacity and budget planning tied to demand; tracking of idle capacity; reallocation of freed resources to priorities.';
a.SD  = 'Realistic scheduling templates; start-time discipline; buffer slots; real-time schedule monitoring (after the upstream causes are addressed).';
a.LR  = 'Patient-experience feedback loops; complaint handling and service recovery; transparent communication after adverse events.';
a.WT  = 'Queue monitoring; demand-based staffing of front desks and clinics; patient flow redesign (after the upstream causes are addressed).';
a.ME  = 'Barcode medication administration; pharmacist verification; independent double checks for high-alert drugs; medication reconciliation.';
a.HAI = 'Hand-hygiene compliance audits; infection prevention bundles; sterilization and environmental cleaning controls; surveillance.';
a.EI  = 'FEFO stock rotation; par levels based on usage; expiry tracking in the inventory system; consolidated purchasing.';
a.CS  = 'Pre-operative assessment clinics and checklists; day-before readiness calls; theatre capacity planning.';
a.UW  = 'Energy and water metering; scheduled shutdown of idle equipment; maintenance of HVAC and medical gas systems.';
end
