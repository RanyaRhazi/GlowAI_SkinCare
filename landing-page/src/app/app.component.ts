import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { HomeComponent } from './home/home.component';
import { MenuComponent } from './menu/menu.component';
import { FooterComponent } from './footer/footer.component';
import { DeviceDetectorService } from './device-detector.service';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet, HomeComponent, MenuComponent, FooterComponent],
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.scss'], // Fixed typo: styleUrl -> styleUrls
})
export class AppComponent {
  isMobile: boolean;

  constructor(private deviceDetectorService: DeviceDetectorService) {
    // Use the service instance to determine if the device is mobile
    this.isMobile = this.deviceDetectorService.isMobile();
  }
}
