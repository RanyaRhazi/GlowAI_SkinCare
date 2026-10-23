import { Component } from '@angular/core';
import { NgClass } from '@angular/common'; // Import NgClass if needed for conditional styling

@Component({
  selector: 'app-menu',
  standalone: true, // Mark it as standalone
  imports: [NgClass], // Add any necessary Angular modules here
  templateUrl: './menu.component.html',
  styleUrls: ['./menu.component.scss'],
})
export class MenuComponent {
  // Component logic here (if needed)
}