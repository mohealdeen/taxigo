'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import {
  Activity, ArrowDownRight, ArrowUpRight, CarFront, ChevronDown, ChevronRight,
  CircleDollarSign, Clock3, FlaskConical, Globe2, LayoutDashboard, MapPin, Moon,
  RefreshCw, Route, Search, Sun, Users, X,
} from 'lucide-react';
import fixture from '@taxigo/demo-data';

type Language = 'en' | 'ar';
type Section = 'overview' | 'rides' | 'zones';
type Ride = (typeof fixture.rides)[number];
type Translate = (english: string, arabic: string) => string;

const statuses: Record<Ride['status'], [string, string]> = {
  in_progress: ['In progress', 'جارية'],
  arriving: ['Arriving', 'في الطريق'],
  completed: ['Completed', 'مكتملة'],
  matching: ['Matching', 'جارٍ البحث'],
};

export function Operations() {
  const [language, setLanguage] = useState<Language>('en');
  const [dark, setDark] = useState(false);
  const [section, setSection] = useState<Section>('overview');
  const [connection, setConnection] = useState<'loading' | 'connected' | 'offline'>('loading');
  const [overview, setOverview] = useState(fixture);
  const request = useRef<AbortController | null>(null);
  const t: Translate = (english, arabic) => language === 'ar' ? arabic : english;
  const number = (value: number) => new Intl.NumberFormat(language).format(value);
  const money = (value: number) => new Intl.NumberFormat(language, {
    style: 'currency', currency: 'AED', maximumFractionDigits: 0,
  }).format(value);

  const refresh = useCallback(async () => {
    request.current?.abort();
    const controller = new AbortController();
    request.current = controller;
    setConnection('loading');
    try {
      const response = await fetch('/api/overview', { signal: controller.signal, cache: 'no-store' });
      if (!response.ok) throw new Error('Overview unavailable');
      const data: typeof fixture = await response.json();
      if (controller.signal.aborted) return;
      setOverview(data);
      setConnection('connected');
    } catch {
      if (controller.signal.aborted) return;
      setOverview(fixture);
      setConnection('offline');
    }
  }, []);

  useEffect(() => {
    void refresh();
    return () => request.current?.abort();
  }, [refresh]);

  useEffect(() => {
    document.documentElement.lang = language;
    document.documentElement.dir = language === 'ar' ? 'rtl' : 'ltr';
  }, [language]);

  const nav = [
    { id: 'overview', icon: LayoutDashboard, title: t('Overview', 'نظرة عامة') },
    { id: 'rides', icon: Route, title: t('Ride activity', 'نشاط الرحلات') },
    { id: 'zones', icon: MapPin, title: t('Service zones', 'مناطق الخدمة') },
  ] as const;
  const active = nav.find((item) => item.id === section)!;

  return (
    <div className={dark ? 'app dark' : 'app'} dir={language === 'ar' ? 'rtl' : 'ltr'}>
      <a className="skip" href="#main">{t('Skip to content', 'انتقل إلى المحتوى')}</a>
      <aside className="sidebar">
        <button className="brand" onClick={() => setSection('overview')} aria-label={t('TaxiGo overview', 'نظرة عامة على TaxiGo')}>
          <span className="brand-mark"><img src="/taxigo-mark.png" alt="" width={43} height={43} /></span>
          <span className="brand-name" dir="ltr">TaxiGo</span>
        </button>
        <p className="side-label">{t('OPERATIONS', 'العمليات')}</p>
        <nav aria-label={t('Operations navigation', 'تنقّل العمليات')}>
          {nav.map(({ id, icon: Icon, title }) => (
            <button key={id} onClick={() => setSection(id)} aria-current={section === id ? 'page' : undefined}>
              <Icon size={18} />
              <span>{title}</span>
            </button>
          ))}
        </nav>
        <div className="sidebar-foot">
          <div className="side-box">
            <FlaskConical size={18} />
            <div>
              <strong>{t('Development', 'بيئة التطوير')}</strong>
              <small>{t('Simulation workspace', 'مساحة بيانات محاكاة')}</small>
            </div>
          </div>
        </div>
      </aside>

      <div className="workspace">
        <header className="topbar">
          <div className="crumb">
            <span>{t('Operations', 'العمليات')}</span>
            <ChevronRight className="directional" size={15} />
            <strong>{active.title}</strong>
          </div>
          <div className="top-actions">
            <button className="control" onClick={() => setLanguage(language === 'en' ? 'ar' : 'en')}>
              <Globe2 size={16} /><span>{t('العربية', 'English')}</span>
            </button>
            <button className="control icon-only" onClick={() => setDark(!dark)}
              aria-label={t('Toggle appearance', 'تبديل المظهر')} aria-pressed={dark}>
              {dark ? <Sun size={17} /> : <Moon size={17} />}
            </button>
          </div>
        </header>

        <main className="content" id="main">
          <div className="page-intro">
            <div>
              <div className="eyebrow"><span />{t('TaxiGo Control Center', 'مركز تحكم TaxiGo')}</div>
              <h1>{section === 'overview' ? t('Operations overview', 'نظرة عامة على العمليات') : active.title}</h1>
              <p>{t('Monitor ride activity and coverage using simulated city data.', 'تابع نشاط الرحلات والتغطية باستخدام بيانات مدينة محاكية.')}</p>
            </div>
            <div className="intro-actions">
              <span className="simulation"><FlaskConical size={15} />{t('Simulation', 'محاكاة')}</span>
              <button className="control" onClick={() => void refresh()} disabled={connection === 'loading'}>
                <RefreshCw size={16} className={connection === 'loading' ? 'spinning' : undefined} />
                {t('Refresh', 'تحديث')}
              </button>
            </div>
          </div>

          {connection !== 'connected' && (
            <p className="connection" role="status">
              {connection === 'loading'
                ? t('Connecting to the simulation API…', 'جارٍ الاتصال بواجهة المحاكاة…')
                : t('Simulation API unavailable. Showing bundled development data.', 'واجهة المحاكاة غير متاحة. يجري عرض بيانات التطوير المرفقة.')}
            </p>
          )}

          {section === 'overview' && (
            <>
              <div className="metrics">
                <Metric icon={Route} title={t('Active rides', 'الرحلات النشطة')} value={number(overview.metrics.activeRides)} detail={t('Across all service zones', 'عبر جميع مناطق الخدمة')} />
                <Metric icon={Users} title={t('Online drivers', 'السائقون المتاحون')} value={number(overview.metrics.onlineDrivers)} detail={t('Available or on route', 'متاحون أو في رحلة')} />
                <Metric icon={Activity} title={t('Completed today', 'المكتملة اليوم')} value={number(overview.metrics.completedToday)} detail={t('Sample completed rides', 'عينة من الرحلات المكتملة')} />
                <Metric icon={CircleDollarSign} title={t('Gross fares', 'إجمالي الأجور')} value={money(overview.metrics.grossFares)} detail={t('Illustrative fare totals', 'إجمالي الأجور التوضيحي')} />
              </div>
              <div className="visuals">
                <ActivityChart activity={overview.activity} t={t} number={number} />
                <ZoneMap zones={overview.zones} t={t} number={number} />
              </div>
            </>
          )}

          {section === 'zones' && <ZoneMap zones={overview.zones} t={t} number={number} expanded />}
          {section !== 'zones' && <RideTable rides={overview.rides} t={t} money={money} />}
        </main>
      </div>
    </div>
  );
}

function Metric({ icon: Icon, title, value, detail }: {
  icon: typeof Route; title: string; value: string; detail: string;
}) {
  return (
    <article className="metric panel">
      <div className="metric-icon"><Icon size={20} /></div>
      <div className="metric-label">{title}</div>
      <strong className="metric-value">{value}</strong>
      <div className="metric-detail">{detail}</div>
    </article>
  );
}

const weekdays: Record<string, string> = {
  Mon: 'الاثنين', Tue: 'الثلاثاء', Wed: 'الأربعاء', Thu: 'الخميس',
  Fri: 'الجمعة', Sat: 'السبت', Sun: 'الأحد',
};

function ActivityChart({ activity, t, number }: {
  activity: typeof fixture.activity; t: Translate; number: (value: number) => string;
}) {
  const [period, setPeriod] = useState('7');
  const data = activity.slice(-Number(period));
  const maximum = Math.max(10, Math.ceil(Math.max(...data.map((item) => item.rides)) / 50) * 50);
  return (
    <section className="panel chart-panel" aria-labelledby="activity-title">
      <div className="panel-heading">
        <div><h2 id="activity-title">{t('Ride volume', 'حجم الرحلات')}</h2><p>{t('Completed rides by day', 'الرحلات المكتملة حسب اليوم')}</p></div>
        <div className="select-wrap">
          <select aria-label={t('Chart period', 'الفترة المعروضة')} value={period} onChange={(event) => setPeriod(event.target.value)}>
            <option value="7">{t('Last 7 days', 'آخر 7 أيام')}</option>
            <option value="3">{t('Last 3 days', 'آخر 3 أيام')}</option>
          </select>
          <ChevronDown size={14} />
        </div>
      </div>
      <div className="plot">
        <div className="axis" aria-hidden="true">
          {[1, .75, .5, .25, 0].map((step) => <span key={step}>{number(Math.round(maximum * step))}</span>)}
        </div>
        <div className="plot-inner">
          <div className="grid-lines" aria-hidden="true" />
          <div className="bars">
            {data.map((item, index) => (
              <div key={item.day} className="bar-col">
                <div
                  className={index === data.length - 1 ? 'bar current' : 'bar'}
                  style={{ height: `${100 * item.rides / maximum}%` }}
                  role="img"
                  aria-label={`${t(item.day, weekdays[item.day] ?? item.day)}: ${number(item.rides)}`}
                  title={number(item.rides)}
                />
                <span>{t(item.day, weekdays[item.day] ?? item.day)}</span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}

const zonePoints = [[48, 47], [70, 61], [32, 29]];

function ZoneMap({ zones, t, number, expanded = false }: {
  zones: typeof fixture.zones; t: Translate; number: (value: number) => string; expanded?: boolean;
}) {
  const [selected, setSelected] = useState(0);
  const zone = zones[selected];
  return (
    <section className={expanded ? 'panel map-panel expanded' : 'panel map-panel'} aria-labelledby="zone-title">
      <div className="panel-heading">
        <div><h2 id="zone-title">{t('Service coverage', 'تغطية الخدمة')}</h2><p>{t('Illustrative city zones', 'مناطق مدينة توضيحية')}</p></div>
        <span className="map-indicator"><MapPin size={17} /></span>
      </div>
      <div className="zone-map">
        {zones.slice(0, zonePoints.length).map((area, index) => (
          <button key={area.name} className={index === selected ? 'map-pin active' : 'map-pin'}
            style={{ left: `${zonePoints[index][0]}%`, top: `${zonePoints[index][1]}%` }}
            aria-label={t(area.name, area.nameAr)} aria-pressed={index === selected} onClick={() => setSelected(index)}>
            <MapPin size={17} />
          </button>
        ))}
      </div>
      {zone && (
        <div className="zone-detail" aria-live="polite">
          <div><strong>{t(zone.name, zone.nameAr)}</strong><small>{t('Selected zone', 'المنطقة المحددة')}</small></div>
          <span><CarFront size={15} /> {number(zone.drivers)} {t('drivers', 'سائقين')}</span>
          <span><Route size={15} /> {number(zone.rides)} {t('rides', 'رحلات')}</span>
        </div>
      )}
    </section>
  );
}

function RideTable({ rides, t, money }: {
  rides: Ride[]; t: Translate; money: (value: number) => string;
}) {
  const [query, setQuery] = useState('');
  const [filter, setFilter] = useState<'all' | Ride['status']>('all');
  const [selected, setSelected] = useState<Ride | null>(null);
  const dialog = useRef<HTMLDialogElement>(null);
  const results = rides.filter((ride) => {
    const text = [ride.id, ride.pickup, ride.pickupAr, ride.destination, ride.destinationAr, ride.driver, ride.driverAr].join(' ').toLowerCase();
    return (filter === 'all' || ride.status === filter) && text.includes(query.trim().toLowerCase());
  });

  useEffect(() => {
    if (selected && !dialog.current?.open) dialog.current?.showModal();
  }, [selected]);

  return (
    <section className="panel ride-panel" aria-labelledby="ride-title">
      <div className="panel-heading ride-heading">
        <div><h2 id="ride-title">{t('Recent rides', 'الرحلات الأخيرة')}</h2><p>{t('Browse the development ride feed.', 'استعرض سجل الرحلات التجريبية.')}</p></div>
        <div className="filters">
          <label className="search"><Search size={16} /><input type="search" value={query} onChange={(event) => setQuery(event.target.value)}
            aria-label={t('Search rides', 'البحث في الرحلات')} placeholder={t('Search rides…', 'ابحث عن رحلة…')} /></label>
          <div className="select-wrap">
            <select aria-label={t('Filter by status', 'التصفية حسب الحالة')} value={filter}
              onChange={(event) => setFilter(event.target.value as typeof filter)}>
              <option value="all">{t('All statuses', 'كل الحالات')}</option>
              {Object.entries(statuses).map(([id, label]) => <option key={id} value={id}>{t(...label)}</option>)}
            </select>
            <ChevronDown size={14} />
          </div>
        </div>
      </div>
      <div className="table-scroll" tabIndex={0} role="region" aria-label={t('Recent rides table', 'جدول الرحلات الأخيرة')}>
        <table>
          <thead><tr>
            <th scope="col">{t('Ride', 'الرحلة')}</th>
            <th scope="col">{t('Route', 'المسار')}</th>
            <th scope="col">{t('Driver', 'السائق')}</th>
            <th scope="col">{t('Status', 'الحالة')}</th>
            <th scope="col">{t('Fare', 'الأجرة')}</th>
            <th scope="col"><span className="sr-only">{t('Details', 'التفاصيل')}</span></th>
          </tr></thead>
          <tbody>
            {results.map((ride) => (
              <tr key={ride.id}>
                <td><strong dir="ltr">{ride.id}</strong><small><Clock3 size={12} /> <bdi>{ride.time}</bdi></small></td>
                <td><strong>{t(ride.pickup, ride.pickupAr)}</strong><small><ArrowDownRight className="directional" size={13} />{t(ride.destination, ride.destinationAr)}</small></td>
                <td>{t(ride.driver, ride.driverAr) || t('Unassigned', 'غير معيّن')}</td>
                <td><span className={`status ${ride.status}`}><i />{t(...statuses[ride.status])}</span></td>
                <td><bdi>{money(ride.fare)}</bdi></td>
                <td><button className="control icon-only" aria-label={`${t('Details for', 'تفاصيل')} ${ride.id}`} onClick={() => setSelected(ride)}><ArrowUpRight className="directional" size={16} /></button></td>
              </tr>
            ))}
            {results.length === 0 && <tr><td className="empty" colSpan={6}>{t('No rides match your filters.', 'لا توجد رحلات مطابقة للتصفية.')}</td></tr>}
          </tbody>
        </table>
      </div>
      <dialog ref={dialog} onClose={() => setSelected(null)} aria-labelledby="ride-detail-title">
        {selected && <>
          <div className="panel-heading">
            <div><h2 id="ride-detail-title" dir="ltr">{selected.id}</h2><p>{t('Simulated ride details', 'تفاصيل رحلة محاكاة')}</p></div>
            <button className="control icon-only" aria-label={t('Close details', 'إغلاق التفاصيل')} onClick={() => dialog.current?.close()}><X size={18} /></button>
          </div>
          <dl>
            <div><dt>{t('Pickup', 'الالتقاء')}</dt><dd>{t(selected.pickup, selected.pickupAr)}</dd></div>
            <div><dt>{t('Destination', 'الوجهة')}</dt><dd>{t(selected.destination, selected.destinationAr)}</dd></div>
            <div><dt>{t('Driver', 'السائق')}</dt><dd>{t(selected.driver, selected.driverAr) || t('Unassigned', 'غير معيّن')}</dd></div>
            <div><dt>{t('Status', 'الحالة')}</dt><dd>{t(...statuses[selected.status])}</dd></div>
            <div><dt>{t('Fare', 'الأجرة')}</dt><dd><bdi>{money(selected.fare)}</bdi></dd></div>
          </dl>
        </>}
      </dialog>
    </section>
  );
}
