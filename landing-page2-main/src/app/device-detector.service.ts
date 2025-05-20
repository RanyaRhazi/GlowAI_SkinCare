import { Injectable } from '@angular/core';

@Injectable({
  providedIn: 'root'
})
export class DeviceDetectorService {

  constructor() { }

  public isMobile(): boolean {
    const userAgent = navigator.userAgent || navigator.vendor;
    return /android|iPhone|iPad|iPod|Opera Mini|IEMobile|Mobile/i.test(userAgent);
  }
}
