declare const overview: {
  mode: 'simulation';
  metrics: { activeRides: number; onlineDrivers: number; completedToday: number; grossFares: number };
  activity: { day: string; rides: number }[];
  rides: {
    id: string;
    pickup: string;
    pickupAr: string;
    destination: string;
    destinationAr: string;
    driver: string;
    driverAr: string;
    status: 'in_progress' | 'arriving' | 'completed' | 'matching';
    fare: number;
    time: string;
  }[];
  zones: { name: string; nameAr: string; drivers: number; rides: number }[];
};
export = overview;
