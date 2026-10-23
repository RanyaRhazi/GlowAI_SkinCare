import { NgClass, NgFor } from '@angular/common';
import { Component } from '@angular/core';
import { FormsModule } from '@angular/forms';

@Component({
  selector: 'app-team',
  standalone: true,
  imports: [NgFor, FormsModule, NgClass],
  templateUrl: './team.component.html',
  styleUrl: './team.component.scss'
})
export class TeamComponent {
  teamMembers = [
    {
      name: 'John Doe',
      role: 'CEO & Founder',
      bio: 'John is the visionary behind this project, leading the charge with over 15 years of experience in the industry.',
      photo: 'assets/images/john_doe.jpg',
    },
    {
      name: 'Jane Smith',
      role: 'Lead Developer',
      bio: 'Jane is our coding expert, transforming ideas into reality with clean, efficient code.',
      photo: 'assets/images/jane_smith.jpg',
    },
    {
      name: 'Robert Brown',
      role: 'Creative Director',
      bio: 'Robert is the creative genius who ensures our designs are both innovative and user-friendly.',
      photo: 'assets/images/robert_brown.jpg',
    },
  ];
}
